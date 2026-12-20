<?php
declare(strict_types=1);

final class SchoolController {
    private School $model;
    private string $role;
    public function __construct(School $model) {
        $this->model=$model;
        $this->role=$model->me['VaiTro'];
    }
    private function score(string $key): ?string {
        $value=str_replace(',','.',input($key,8,true));
        if ($value==='') return null;
        if (!preg_match('/^(?:[0-9](?:\.[0-9]{1,2})?|10(?:\.0{1,2})?)$/D',$value)) {
            throw new DomainException('Nhập điểm từ 0 đến 10, tối đa hai chữ số thập phân.');
        }
        return $value;
    }
    private function contact(): array {
        $mail=input('email',150);
        $tel=input('phone',20,true);
        if(!filter_var($mail,FILTER_VALIDATE_EMAIL)) throw new DomainException('Địa chỉ email không hợp lệ.');
        if($tel!=='' && !preg_match('/^\+?[0-9 .()-]{8,19}$/D',$tel)) throw new DomainException('Kiểm tra số điện thoại.');
        return [$mail,$tel?:null];
    }
    public function post(string $action):void {
        $staff=['student','teacher','class','enroll','transfer','remove'];
        $map=['ADMIN'=>array_merge($staff,['account','user']),'GIAOVU'=>$staff,'TK'=>['review'],
            'GV'=>['score','erase','review','contact'],'SV'=>['contact']];
        if(!in_array($action,$map[$this->role]??[],true)) throw new DomainException('Vai trò của bạn không được thao tác này.');
        $back=[];
        if($action==='student'||$action==='teacher'){
            $sv=$action==='student';
            [$mail,$phone]=$this->contact();
            $birthday=$sv?input('birthday',10,true):'';
            if($birthday!=='' && (date('Y-m-d',strtotime($birthday)?:0)!==$birthday || $birthday>date('Y-m-d'))) throw new DomainException('Ngày sinh không hợp lệ.');
            $id=code('id');
            $args=[$sv?'SV':'GV',$id,input('name',100),input('group',$sv?20:100),$mail,$phone,
             $birthday?:null,$sv?input('gender',20,true):null,$sv?input('address',200,true):null,$sv?input('major',100,true):null,integer('edit',0,1)];
            $back=['tab'=>$action,'view'=>$id]; $action='person';
        }elseif($action==='remove'){
            $what=code('kind');
            $back=['tab'=>match($what){'SV'=>'student','GV'=>'teacher','LHP'=>'classes',default=>throw new DomainException('Lựa chọn không hợp lệ.')}];
            $args=[$what,code('id')];
        }elseif($action==='contact'){
            [$mail,$phone]=$this->contact();
            $args=[$mail,$phone,$this->role==='SV'?input('address',200,true):null];
            $back=['tab'=>'mine'];
        }elseif($action==='account'){
            $args=[input('account',40),integer('active',0,1)];$back=['tab'=>'accounts'];
        }elseif($action==='user'){
            $op=code('op'); $name=strtolower(input('login',20));
            if(!preg_match('/^[a-z0-9_]{2,20}$/D',$name)) throw new DomainException('Tên tài khoản chỉ gồm chữ không dấu, số và gạch dưới.');
            $role=$op==='DELETE'?'':code('role');
            $ref=match($role){'GV'=>code('gv'),'SV'=>code('sv'),default=>null};
            $pw=$_POST['newpass']??'';
            if(!is_string($pw)||strlen($pw)>128||(($op==='ADD'||$pw!=='')&&mb_strlen($pw)<10)) throw new DomainException('Mật khẩu cần từ 10 ký tự và tối đa 128 byte.');
            $args=[$op,'q66_'.$name,$role,$ref,$pw];$back=['tab'=>'accounts'];
        }else{
            $id=code('class'); $back=['tab'=>'classes','id'=>$id];
            $args=match($action){
                'class'=>[$id,code('subject'),input('title',100),code('teacher'),integer('term',1,3),integer('year',2000,2100),integer('max',1,500),integer('edit',0,1)],
                'enroll'=>[$id,code('student'),input('op',8)],
                'transfer'=>[$id,code('target'),code('student')],
                'score'=>[$id,code('student'),$this->score('qt'),$this->score('exam')],
                'erase'=>[$id,code('student'),null,null],
                'review'=>[$id,input('op',16)]
            };
            if($action==='erase')$action='score';
            if($action==='review'&&$this->role==='TK'&&$args[1]==='TRA') unset($back['id']);
        }
        $this->model->save($action,$args);
        $_SESSION['flash']=['ok','Đã cập nhật dữ liệu.'];
        go($back);
    }
    public function page():array {
        $m=$this->model;$r=$this->role;
        $nav=menus66($r);
        $tab=$_GET['tab']??(isset($_GET['id'])?'classes':'home');
        if(!is_string($tab)||!isset($nav[$tab]))$tab='home';
        $data=['file'=>$tab,'title'=>$nav[$tab],'tab'=>$tab,'nav'=>$nav];
        $staff=in_array($r,['ADMIN','GIAOVU'],true);
        if($tab==='home'){
            if($r==='SV'){
                $data['registrations']=$m->roster(); $data['grades']=$m->mine();
            } else {
                $data['classes']=$m->classes();
                if($staff||$r==='TK'){
                    $data['studentCount']=count($m->directory('SV'));
                    $data['teacherCount']=count($m->directory('GV'));
                }
                if($r==='ADMIN')$data['accountCount']=count($m->accounts());
            }
        } elseif(in_array($tab,['student','teacher','mine'],true)){
            $sv=$tab==='student'||($tab==='mine'&&$r==='SV');
            $people=$m->directory($sv?'SV':'GV');
            $item=null;$mode='list';
            if($tab==='mine'){ $item=$people[0]??null;$mode='view'; }
            elseif(isset($_GET['new'])&&$staff)$mode='new';
            elseif(isset($_GET['edit'])||isset($_GET['view'])){
                foreach($people as $person) if($person['Ma']===($_GET['edit']??$_GET['view']??''))$item=$person;
                if($item)$mode=isset($_GET['edit'])&&$staff?'edit':'view';
            }
            $data['file']='directory'; $data+=compact('sv','people','item','mode','staff');
            if($item&&$mode==='view'){
                $data['links']=$sv?$m->roster($item['Ma']):array_filter($m->classes(),fn($x)=>$x['MaGV']===$item['Ma']);
            }
        } elseif($tab==='accounts'){
            $data['accounts']=$m->accounts();$data['assigned']=null;
            foreach($data['accounts'] as $a) if($a['TenDangNhap']===($_GET['edit']??'')&&$a['TenDangNhap']!==$m->me['TenDangNhap'])$data['assigned']=$a;
            if($data['assigned']||isset($_GET['new'])) {
                $data['students']=$m->directory('SV'); $data['teachers']=$m->directory('GV');
            }
        } elseif($tab==='personal') $data['grades']=$m->mine();
        elseif($tab==='roster') $data['registrations']=$m->roster();
        elseif($tab==='classes'||$tab==='report'){
            $classes=$m->classes(); $current=null;
            foreach($classes as $c) if($c['MaLHP']===($_GET['id']??''))$current=$c;
            $data+=compact('classes','current');
            if($tab==='report'){
                $data['reports']=[];
                foreach($classes as $c) if($c['TrangThai']==='DA_CONG_BO') $data['reports'][]=$c+$m->stats($c['MaLHP']);
                return $data;
            }
            if($staff){
                $data['teachers']=array_map(fn($x)=>['MaGV'=>$x['Ma'],'HoTen'=>$x['HoTen']],$m->directory('GV'));
                if($current) $data['students']=array_map(fn($x)=>['MaSV'=>$x['Ma'],'HoTen'=>$x['HoTen']],$m->directory('SV'));
            }
            if($current){
                $id=$current['MaLHP'];$data['title']=$current['TenMon'];$data['file']='detail';$data['grades']=$m->grades($id);
                if($r==='TK'&&$current['TrangThai']==='DA_CONG_BO')$data['stats']=$m->stats($id);
            }
        }
        return $data;
    }
}
