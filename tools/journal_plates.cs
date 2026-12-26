// Original etched trade plates for the Folio House catalogue. This generator
// makes the drawings from strokes, hand-set geometry and layered hatching.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using P=System.Drawing.PointF;
static public class FolioPlates {
    static Graphics g;
    static Random rng = new Random(52463);
    static float R(){return (float)rng.NextDouble();}
    static float sin(float a){return (float)Math.Sin(a);}
    static float cos(float a){return (float)Math.Cos(a);}
    static Color C(string s){return ColorTranslator.FromHtml("#"+s);}
    static Color A(Color c,int a){return Color.FromArgb(a,c);}
    static Color tone(Color c,float t){return Color.FromArgb((int)(c.R*t),(int)(c.G*t),(int)(c.B*t));}
    static Color ink=C("352921"),green=C("3b5345"),paper=C("f2e6c7"),light=C("ffefd0"),
        wood=C("c19661"),nut=C("976b42"),red=C("a3593a"),brass=C("d6a348"),jade=C("7c9882");
    static P p(float x,float y){return new P(x,y);}
    static P iso(float x,float h,float z){return p(x*.907f+z*.532f,x*.222f-h*.895f-z*.428f);}
    static P add(P x,P y){return new P(x.X+y.X,x.Y+y.Y);}
    static P mul(P x,float t){return new P(x.X*t,x.Y*t);}
    static P mix(P x,P y,float t){return add(mul(x,1-t),mul(y,t));}
    static void ln(P a,P b,Color c,float width=1){
        using(var pen=new Pen(c,width)){
            pen.StartCap=pen.EndCap=LineCap.Round;
            g.DrawLine(pen,a,b);
        }
    }
    static void bz(P a,P b,P c,P d,Color tint,float width=1){
        using(var pen=new Pen(tint,width)){
            pen.StartCap=pen.EndCap=LineCap.Round;
            g.DrawBezier(pen,a,b,c,d);
        }
    }
    static void dot(P at,float rx,float ry,Color fill,Color edge,float width=1){
        var bounds=new RectangleF(at.X-rx,at.Y-ry,rx*2,ry*2);
        using(var b=new SolidBrush(fill))g.FillEllipse(b,bounds);
        if(width>0)using(var pen=new Pen(edge,width))g.DrawEllipse(pen,bounds);
    }
    static void hatch(GraphicsPath shape,float spacing=5,float slope=.36f,Color? tint=null){
        var keep=g.Save();g.SetClip(shape,CombineMode.Intersect);var b=shape.GetBounds();
        var sw=b.Height*slope;
        float l=b.Left-Math.Max(sw,0),r=b.Right-Math.Min(sw,0);
        for(float x=l;x<r;x+=spacing)ln(p(x,b.Top),p(x+sw,b.Bottom),tint??A(ink,116),.53f+R()*.29f);
        g.Restore(keep);
    }
    static void face(Color fill,float weight,float hs,params P[] pts){
        using(var path=new GraphicsPath()){
            path.AddPolygon(pts);
            using(var b=new SolidBrush(fill))g.FillPath(b,path);
            if(hs>0)hatch(path,hs);
            if(hs>0&&hs<3)hatch(path,hs*1.71f,-.63f);
            if(weight>0)using(var pen=new Pen(ink,weight)){pen.LineJoin=LineJoin.Round;g.DrawPath(pen,path);}
        }
    }
    static void board(float x,float y,float z,float w,float h,float d,Color c,float k=1.34f,bool grained=false){
        P a=iso(x,y+h,z),b=iso(x+w,y+h,z),f=iso(x,y,z),e=iso(x+w,y,z),r=iso(x+w,y+h,z+d);
        face(tone(c,.88f),k,4.4f,a,b,e,f);
        face(tone(c,.66f),k,2.7f,b,r,iso(x+w,y,z+d),e);
        face(c,k,0,a,b,r,iso(x,y+h,z+d));
        if(h>4){
            ln(iso(x+1,y+h-1.6f,z),iso(x+w-1,y+h-1.6f,z),A(light,172),.84f);
            ln(iso(x+1,y+1.15f,z),iso(x+w-1,y+1.15f,z),A(ink,152),.63f);
        }
        if(grained){
            for(int i=0;i<w*d/124;i++){
                float v=z+d*R(),s=x+w*R(),e2=s+(x+w-s)*R();
                ln(iso(s,y+h,v),iso(e2,y+h,v),A(ink,100),.44f);
            }
            for(int i=0;i<w*h/128;i++){
                float v=y+h*R(),s=x+w*R(),e2=s+(x+w-s)*R();
                ln(iso(s,v,z),iso(e2,v,z),A(ink,141),.46f);
            }
        }
    }
    static void rim(float x,float y,float z,float w,float d,float trim,Color c,float width=1.3f){
        P[] path={iso(x+trim,y,z+trim),iso(x+w-trim,y,z+trim),iso(x+w-trim,y,z+d-trim),iso(x+trim,y,z+d-trim)};
        using(var p1=new Pen(c,width))g.DrawPolygon(p1,path);
    }
    static void dome(P at,float rx,float ry,Color c){
        dot(at,rx,ry,tone(c,.87f),ink,1.1f);
        dot(add(at,p(-rx*.21f,-ry*.18f)),rx*.69f,ry*.69f,c,ink,0);
        dot(add(at,p(-rx*.33f,-ry*.34f)),rx*.22f,ry*.23f,light,ink,0);
    }
    static void nail(P at,float size=2){
        dome(at,size,size*.96f,brass);
        ln(add(at,p(-size*.54f,size*.36f)),add(at,p(size*.54f,-size*.36f)),A(ink,190),.58f);
    }
    static void rod(P from,P to,float d,Color c){
        ln(from,to,ink,d+2);ln(from,to,c,d);
        ln(add(from,p(-d*.16f,-d*.16f)),add(to,p(-d*.16f,-d*.16f)),A(light,156),d*.22f);
    }
    static void shadow(float x,float y,float w){
        for(int i=0;i<54;i++){
            float t=i/27f-1;
            float width=(1-t*t)*w*(.73f+R()*.34f);
            ln(p(x-width+R()*5,y+15*t),p(x+width*.92f,y+t*15-1),A(ink,(int)(92+91*R())),.4f+R()*.32f);
        }
    }
    static void book(float x,float y,float z,float w,float h,float d,Color c,bool title=true){
        board(x,y,z,w,2,d,c,1);
        board(x+2,y+2,z+2,w-4,h-4,d-4,paper,.8f);
        for(int i=0;i<h*2;i++){
            float v=y+2+R()*(h-5),p0=z+3+R()*d*.45f;
            ln(iso(x+w-2,v,p0),iso(x+w-2,v,p0+R()*(z+d-2-p0)),A(ink,155),.45f);
        }
        face(tone(c,.86f),1.4f,3.5f,iso(x,y,z),iso(x+w-1,y,z),iso(x+w-1,y+h,z),iso(x,y+h,z));
        for(float i=3;i<h;i+=h*.4f)ln(iso(x+1,y+i,z),iso(x+w-2,y+i,z),A(brass,165),.85f);
        for(int i=0;i<4;i++){
            float a=x+w*new float[]{.07f,.14f,.86f,.93f}[i];
            ln(iso(a,y+1,z),iso(a,y+h-1,z),ink,3);ln(iso(a,y+1,z),iso(a,y+h-1,z),brass,1.65f);
        }
        face(tone(c,.62f),.4f,0,iso(x+w*.23f,y+h-2,z),iso(x+w*.77f,y+h-2,z),iso(x+w*.77f,y+2,z),iso(x+w*.23f,y+2,z));
        for(int i=0;i<w*.24f;i++){
            float a=x+w*.26f+i*2;
            ln(iso(a,y+h*.36f,z),iso(a+R(),y+h*(.47f+.25f*R()),z),brass,.86f);
        }
        board(x,y+h-2,z,w,2,d,c,.95f);
        rim(x,y+h,z,w,d,4,brass);rim(x,y+h,z,w,d,6.7f,brass,.55f);
        if(title){
            float mid=x+w/2,k=y+h;
            P a=iso(mid-w*.12f,k,z+d*.21f),b=iso(mid+w*.13f,k,z+d*.74f);
            ln(a,b,brass,1.53f);
            for(int i=1;i<14;i++){
                float u=i/14f,m=w*.14f*sin(u*3.14f);P t=mix(a,b,u);
                ln(t,add(t,p(-m*.66f,-m*.68f)),brass,1.73f);
                ln(t,add(t,p(m*.84f,m*.12f)),brass,1.73f);
            }
            foreach(int j in new int[]{-1,1}){
                float v=mid+j*w*.246f;
                ln(iso(v,k,z+d*.33f),iso(v,k,z+d*.63f),brass,.83f);
            }
        }
    }
    static void tray(bool felt){
        shadow(2,33,92);
        board(-85,0,-52,170,6,104,nut,1.2f,true);
        board(-85,6,46,170,28,6,wood,1,true);
        board(-85,6,-46,6,28,92,wood,1,true);
        board(-78,6,-46,156,2,92,felt?green:wood,1f,!felt);
        if(felt){
            rim(-78,8,-46,156,92,6,brass,.97f);
            for(int i=0;i<7;i++){
                float x=-68+i*20.1f;
                board(x-2,8,-38,1.9f,8,76,wood,.65f);
                float z=-8+14*sin(i*1.24f);
                board(x,8,z,14,14,14,i%2==0?red:paper,.8f);
                dot(iso(x+7,22,z+7),2.3f,1.2f,ink,ink,0);
                for(int j=0;j<3;j++)dot(iso(x+3+4*j,11+4*j,z),.97f,1.12f,ink,ink,0);
            }
        }else{
            book(-73,8,-40,77,23,72,red,true);
            book(-68,31,-35,79,17,64,green,true);
            for(int i=0;i<4;i++)board(20+i*13,8,-32,11,31+i%3*5,59,i%2==1?red:paper,.87f);
        }
        board(-85,6,-52,170,28,6,wood,1.1f,true);
        board(79,6,-46,6,28,92,wood,1,true);
        for(int i=-1;i<=1;i+=2){
            float x=82*i;
            for(int z=-22;z<25;z+=44){
                rod(iso(x,35,z),iso(x,49,z),3.3f,brass);
                nail(iso(x,35,z),3);
            }
            rod(iso(x,49,-22),iso(x,49,22),4,nut);
            for(int y=12;y<34;y+=15)nail(iso(79*i,y,-52),1.9f);
        }
        board(-18,12,-53,36,16,1,brass,.83f);
        board(-14,15,-54,28,9,1,paper,.62f);
        ln(iso(-9,20,-54),iso(8,20,-54),ink,.83f);
    }
    static void scanner(){
        shadow(-1,48,82);
        for(int i=0;i<3;i++){
            var save=g.Save();g.TranslateTransform(-6+i*2,18-i*3);g.RotateTransform(i*7-13);
            board(-71,1,-53,116,1.2f,109,new Color[]{nut,green,red}[i],1.1f);
            for(int j=0;j<48;j++){
                float x=-70+j*2.38f;
                ln(iso(x,2,-53),iso(x,2,55),A(paper,109),.52f);
                ln(iso(x,2,-53),iso(x-1.35f,2,-56-R()*7),ink,.72f);
                ln(iso(x,2,-53),iso(x+1,2,-56-R()*7),red,.88f);
            }
            for(int j=0;j<31;j++){
                float z=-52+j*3.5f;
                ln(iso(-70,2,z),iso(44,2,z),A(ink,125),.74f);
            }
            g.Restore(save);
        }
        P c=p(-23,-17);var st=g.Save();g.TranslateTransform(c.X,c.Y);g.RotateTransform(31);
        rod(p(39,0),p(65,0),10,brass);rod(p(63,0),p(130,0),17,nut);
        for(int x=62;x<=132;x+=(x<72||x>=120)?4:51)rod(p(x,-8),p(x,8),3,brass);
        for(int i=0;i<8;i++)ln(p(71,-6+i*1.7f),p(120,-6+i*1.7f+R()),A(ink,140),.54f);
        dome(p(134,0),7,8,brass);g.Restore(st);
        dot(c,50,48,ink,ink,1);
        dot(add(c,p(0,-3)),50,47,brass,ink,1.3f);
        dot(add(c,p(0,-3)),47,44,brass,light,1);
        dot(add(c,p(0,-3)),44,41,nut,ink,1.8f);
        using(var shape=new GraphicsPath()){
            shape.AddEllipse(c.X-41,c.Y-42,82,78);
            var k=g.Save();g.SetClip(shape,CombineMode.Intersect);
            for(int i=0;i<16;i++){
                float y=c.Y-42+i*6;
                for(int j=0;j<10;j++){
                    float x=c.X-56+j*11+(i%2==1?4:0);
                    rod(p(x,y),p(x+3,y+6),4.6f,red);rod(p(x+3,y+6),p(x+7,y),4.6f,red);
                }
            }
            ln(p(-41,-72),p(-77,-10),A(light,169),14);
            ln(p(-27,-72),p(-63,-10),A(light,149),5);g.Restore(k);
        }
        dot(add(c,p(0,-3)),41,39,A(paper,29),ink,1.3f);
    }
    static void folder(){
        shadow(2,36,94);
        book(-72,0,-46,140,20,92,red);
        P a=iso(-68,35,-47),b=iso(1,27,-46),c=iso(68,35,-46);
        for(int i=0;i<7;i++){
            float z=-43+i*.6f;float height=24+i*1.4f;
            for(int j=0;j<2;j++){
                float x=-67+j*67;
                using(var path=new GraphicsPath()){
                    P u=iso(x,height,z),v=iso(x+67,height,z);
                    P u2=iso(x,height,z+88),v2=iso(x+67,height,z+88);
                    path.AddBezier(u,add(u,p(13,-16)),add(v,p(-19,-13)),v);
                    path.AddLine(v,v2);path.AddBezier(v2,add(v2,p(-19,-13)),add(u2,p(13,-16)),u2);
                    path.AddLine(u2,u);using(var br=new SolidBrush(paper))g.FillPath(br,path);
                    using(var pen=new Pen(ink,.79f))g.DrawPath(pen,path);
                }
            }
        }
        for(int i=0;i<15;i++){
            float z=-30+i*4.48f;
            for(int j=-1;j<1;j++){
                float x=j*67;
                bz(iso(x+7,37,z),iso(x+21,48,z),iso(x+45,45,z),iso(x+59,37,z),A(ink,157),.68f);
            }
        }
        var st=g.Save();g.TranslateTransform(-6,-14);g.RotateTransform(-31);
        using(var path=new GraphicsPath()){
            path.AddBezier(-95,-1,-69,-13,51,-15,80,-11);
            path.AddBezier(80,-11,106,-8,96,10,78,11);
            path.AddBezier(78,11,25,13,-71,11,-95,-1);
            using(var br=new SolidBrush(light))g.FillPath(br,path);
            using(var pen=new Pen(ink,1.54f))g.DrawPath(pen,path);
            bz(p(-89,-1),p(-56,7),p(75,11),p(83,4),nut,1.2f);
            dot(p(74,-1),4,4,nut,ink,1);
            for(int i=0;i<5;i++)ln(p(48+i*3,-11),p(48+i*3,10),nut,.83f);
        }
        g.Restore(st);
    }

    static void swift(){
        shadow(0,65,65);
        board(-41,-68,-17,82,7,34,nut,1.3f,true);board(-36,-61,-15,72,6,30,wood,1.3f,true);
        rod(p(0,-11),p(0,52),10,nut);rod(p(0,-68),p(0,3),4,brass);
        dome(p(0,-65),7,7,nut);
        for(int t=0;t<8;t++){
            float a=(t+.5f)*.785398163f;
            float x=-92*cos(a),dy=-12*sin(a);
            if(t==4){
                for(int i=0;i<17;i++){
                    float y=-31+i*1.29f;
                    bz(p(-88,y),p(-59,y-14),p(60,y-14),p(88,y),i%2==0?nut:red,1.95f);
                }
            }
            P k=p(x,-43+dy),m=p(x,1+dy),top=p(0,-53),bottom=p(0,7);
            if(t>=4||t==1||t==2)rod(k,m,3.78f,wood);
            rod(k,bottom,4,wood);rod(m,top,4,wood);
            nail(mix(k,bottom,.38f),2.78f);nail(k,2.86f);nail(m,2.86f);
        }
        for(int i=0;i<15;i++){
            float y=-31+i*1.32f;
            bz(p(-88,y),p(-62,y+16),p(64,y+16),p(88,y),i%2==0?nut:red,1.96f);
            bz(p(-88,y),p(-62,y+16),p(64,y+16),p(88,y),i%3==0?light:ink,.59f);
        }
        for(int i=0;i<4;i++)dot(p(0,3+i*3.5f),9,3,i%2==1?wood:nut,ink,1);
        rod(p(0,8),p(19,8),4.6f,brass);dome(p(21,8),4,5,nut);
        bz(p(68,-13),p(95,-5),p(36,38),p(115,51),red,1.42f);
    }
    static void press(){
        shadow(0,30,85);
        board(-81,0,-48,151,8,92,nut,1.23f,true);
        board(-76,8,-44,141,7,85,wood,1.1f,true);
        board(-58,15,-38,105,5,62,green);
        rim(-58,20,-38,105,62,5,brass,.83f);
        board(-37,21,-64,64,1,67,paper,.93f);
        rim(-37,22,-64,64,67,4,red,1.11f);
        for(int k=-32;k<=25;k+=5)ln(iso(k,22,-56),iso(k,22,-46-R()*7),A(ink,192),.54f);
        board(-48,19,2,89,33,28,green,1.2f);
        board(-43,38,-29,79,6,52,ink,.95f);
        board(-44,44,-30,81,6,54,brass,1.34f);
        board(-41,50,-29,75,9,52,green,1.1f);
        for(int i=0;i<2;i++){
            float x=-50+93*i;
            rod(iso(x,16,-11),iso(x,75,-11),6,brass);
            dome(iso(x,77,-11),5,6,brass);
            for(int j=0;j<7;j++){
                P q=iso(x,19+j*3,-11);
                ln(add(q,p(-6,-1)),add(q,p(5,1)),ink,2);
                ln(add(q,p(-6,-2)),add(q,p(5,0)),brass,.8f);
            }
            board(x-7,48,-17,15,13,12,green,1);
        }
        board(-56,59,-17,107,12,26,green,1.2f);
        rod(iso(-24,69,-7),iso(-16,90,-7),9,nut);
        rod(iso(18,69,-7),iso(-16,90,-7),11,green);
        rod(iso(-16,90,-7),iso(66,143,-7),8,brass);
        rod(iso(53,135,-7),iso(106,168,-7),13,nut);
        dome(iso(-16,90,-7),9,8,brass);nail(iso(-16,90,-7),5);
        for(int i=-45;i<=40;i+=25)nail(iso(i,65,-17),2.75f);
    }
    static void bookends(){
        shadow(0,30,92);
        for(int i=-1;i<=1;i+=2){
            board(i*61-29,0,-41,56,7,82,wood,1.18f,true);
            board(i*55-4,7,-39,8,84,78,nut,1.18f,true);
            for(int j=0;j<5;j++)board(i*55-6,78+j*3,-40-j*.6f,12,3,80+j*1.2f,j%2==1?nut:wood,.87f);
            for(int j=0;j<2;j++){
                float z=j==0?23:-30;
                P a=iso(i*57,15,z),b=iso(i*84,15,z),c=iso(i*57,74,z);
                using(var path=new GraphicsPath()){
                    path.AddLine(a,b);path.AddBezier(b,add(b,p(1,-25)),add(c,p(0,27)),c);path.AddLine(c,a);
                    using(var br=new SolidBrush(wood))g.FillPath(br,path);hatch(path,3.65f);
                    using(var pen=new Pen(ink,1.24f))g.DrawPath(pen,path);
                }
                for(int k=0;k<3;k++){
                    dome(iso(i*(66-k*2),20+k*10,z),6-k,6-k,nut);
                    nail(iso(i*(66-k*2),20+k*10,z),2);
                }
            }
            for(int k=0;k<3;k++)board(i*68-16,7+k*3,-39,32,3,78,k%2==0?wood:nut,.82f);
        }
        float x=-50;
        Color[] colors={green,red,wood,nut,green,red};
        int[] ww={19,15,14,18,18,14};
        for(int i=0;i<6;i++){
            int h=87+i*11%31;float w=ww[i];
            board(x,3,-32,w,h,69,colors[i],1.25f);
            board(x+1,3+h,-29,w-2,.85f,65,paper,.85f);
            for(float y=0;y<=1;y+=1){
                for(int j=0;j<2;j++)ln(iso(x+1,9+(h-17)*y+j*4,-32),iso(x+w-1,9+(h-17)*y+j*4,-32),brass,1.45f);
            }
            board(x+2,h-35,-32,w-4,17,.73f,tone(colors[i],.7f),.64f);
            for(int k=0;k<4;k++)ln(iso(x+4,h-32+k*3,-32),iso(x+w-4-R()*3,h-32+k*3,-32),brass,.85f);
            x+=w;
        }
    }
    static void field(){
        shadow(0,28,99);
        board(-77,0,-36,154,56,72,nut,1.5f,true);
        board(-78,54,-37,156,16,74,nut,1.5f,true);
        rim(-78,70,-37,156,74,4,brass,.8f);
        rim(-78,70,-37,156,74,6,ink,.68f);
        for(int i=-1;i<=1;i+=2){
            float x=i*56;
            board(x-6,0,-38,12,71,1,red,1.05f);board(x-6,70,-38,12,1,76,red,1.05f);
            for(int j=-1;j<=1;j+=2)for(int k=0;k<14;k++){
                ln(iso(x+j*4,2+k*5,-38),iso(x+j*4,4+k*5,-38),A(light,160),.68f);
                ln(iso(x+j*4,71,-34+k*5),iso(x+j*4,71,-32+k*5),A(light,160),.68f);
            }
            board(x-8,40,-39,16,15,2,brass,.94f);
            board(x-6,42,-40,12,11,2,red,.81f);
            nail(iso(x,47,-40),2.56f);
            for(int j=0;j<2;j++){
                float h=j==0?0:61;
                board(i*72-6,h,-38,12,10,1,brass,.97f);
                nail(iso(i*72,h+5,-38),2.13f);
            }
            board(i*26-5,70,-6,10,4,12,brass,1);
        }
        board(-11,34,-39,22,23,3,brass,.82f);
        dot(iso(0,46,-40),4,4,ink,ink,1);
        P a=iso(-26,75,0),b=iso(26,75,0),c=iso(-26,103,0),d=iso(26,103,0);
        bz(a,c,d,b,ink,10);bz(a,c,d,b,red,7);
        bz(a,c,d,b,light,1);
    }
    static void stack(){
        shadow(3,33,88);
        book(-72,0,-54,137,26,105,red);
        book(-55,26,-40,129,20,93,nut);
        book(-63,46,-48,122,27,87,green);
        face(red,1,0,iso(30,45,-45),iso(41,45,-45),iso(38,40,-77),iso(31,44,-74),iso(25,40,-77));
        ln(iso(34,44,-45),iso(31,44,-74),brass,.92f);
    }
    static void ball(float x,float y,float r,Color tint){
        dot(p(x,y),r,r,tint,ink,1.58f);
        var keep=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(r/45,r/45);
        using(var shape=new GraphicsPath()){
            shape.AddEllipse(-45,-45,90,90);g.SetClip(shape,CombineMode.Intersect);
            foreach(float angle in new float[]{6,-67,155,82}){
                var s=g.Save();g.RotateTransform(angle);
                for(int i=0;i<11;i++){
                    float h=-51+i*3.1f,hh=h+23+7*R();
                    P a=p(-52,h+R()),b=p(-28,hh+R()),c=p(25,hh-2+R()),d=p(53,h-11+R());
                    bz(a,b,c,d,ink,5.6f);bz(a,b,c,d,i%3==0?tone(tint,.83f):tint,4.45f);
                    bz(a,b,c,d,A(light,100),.79f);
                }
                g.Restore(s);
            }
            hatch(shape,3.85f,-.28f,A(ink,70));
            for(int i=0;i<19;i++){
                float d=1.31f+i*2.34f;
                bz(p(-41+d,34),p(-30+d,41),p(-12+d,41),p(-5+d,30),A(ink,147),.67f);
            }
        }
        g.Restore(keep);
    }
    static void yarn(){
        shadow(3,50,81);
        rod(p(-41,26),p(63,-71),3.8f,wood);dome(p(63,-71),5,5,brass);
        rod(p(-2,28),p(-75,-68),3.8f,wood);dome(p(-75,-68),5,5,brass);
        ball(-22,3,52,red);ball(42,22,39,jade);
        bz(p(-34,40),p(-107,85),p(-88,9),p(-107,41),ink,4.4f);
        bz(p(-34,40),p(-107,85),p(-88,9),p(-107,41),red,2.5f);
        bz(p(49,59),p(105,76),p(69,10),p(113,33),ink,4.4f);
        bz(p(49,59),p(105,76),p(69,10),p(113,33),jade,2.5f);
    }
    static void dice(){
        shadow(0,42,87);
        P[] v=new P[6],w=new P[6];
        for(int i=0;i<6;i++){
            float a=(float)(Math.PI*(i*2-1)/6.0);
            v[i]=p(-27+59*cos(a),-9+59*sin(a));w[i]=p(-26+35*cos(a+.31f),-10+33*sin(a+.31f));
        }
        for(int i=0;i<6;i++){
            int j=(i+1)%6;
            face(i%2==0?green:jade,1.2f,4.5f,v[i],v[j],w[i]);
            face(i%2==0?jade:green,1.2f,2.4f,v[j],w[i],w[j]);
        }
        for(int i=0;i<6;i+=2)face(i==2?green:jade,1.3f,5,w[i],w[i+1],w[(i+2)%6]);
        face(green,1.3f,5,w[0],w[2],w[4]);
        // Inlaid twenty, drawn as cut strokes on the central face.
        bz(p(-38,-10),p(-38,-18),p(-26,-17),p(-30,-11),paper,1.7f);
        ln(p(-30,-11),p(-38,-3),paper,1.7f);ln(p(-38,-3),p(-29,-3),paper,1.7f);
        dot(p(-22,-9),4,6,green,paper,1.7f);
        var k=g.Save();g.TranslateTransform(50,50);
        board(-24,0,-24,48,48,48,paper,1.46f);
        for(int i=0;i<4;i++)dot(iso(i%2==0?-13:13,i<2?11:37,-24),3.7f,4,ink,ink,0);
        for(int i=0;i<3;i++)dot(iso(12-i*12,48,15-i*15),4,2.4f,ink,ink,0);
        for(int i=0;i<2;i++)dot(iso(24,11+i*26,-12+i*24),2.4f,4,ink,ink,0);
        g.Restore(k);
        face(red,1.37f,4,p(-99,52),p(-79,0),p(-48,57));face(nut,1.4f,2.4f,p(-79,0),p(-48,57),p(-25,34));
        ln(p(-81,30),p(-81,43),paper,1.7f);ln(p(-81,30),p(-85,34),paper,1.7f);
    }
    static void catalogue(){
        shadow(0,32,95);
        board(-68,0,-44,136,82,88,nut,1.24f,true);
        for(int i=-1;i<=1;i+=2)for(int j=2;j>=0;j--){
            float x=i*32,z=j==1&&i==1?-72:-47;
            board(x-29,5+j*25,z,59,22,-z-44,wood,1f,true);
            if(j==1&&i==1)for(int m=0;m<6;m++){board(x-24,19,z+3+m*3,48,9+m%3*2,1,paper,.85f);}

            board(x-14,12+j*25,z-1,28,11,1,brass,1f);
            board(x-11,14+j*25,z-2,22,6,1,paper,.8f);
            nail(iso(x,9+j*25,z-2),3);
        }
        board(-71,82,-46,142,6,92,wood,1.33f,true);
        board(-70,88,-45,140,2,90,nut,.79f);
    }
    public static void Draw(string root){
        using(var b=new Bitmap(2240,1056,PixelFormat.Format32bppArgb))
        using(g=Graphics.FromImage(b)){
            g.SmoothingMode=SmoothingMode.AntiAlias;
            g.ScaleTransform(2,2);
            for(int i=0;i<12;i++){
                var state=g.Save();
                g.TranslateTransform((i%4)*280+140,(i/4)*176+88);
                g.SetClip(new Rectangle(-140,-88,280,176));
                if(i==0){g.TranslateTransform(0,16);tray(false);}
                if(i==1)scanner();
                if(i==2){g.TranslateTransform(0,24);folder();}
                if(i==3)swift();
                if(i==4){g.TranslateTransform(0,16);tray(true);}
                if(i==5){g.TranslateTransform(0,29);g.ScaleTransform(.81f,.81f);press();}
                if(i==6){g.TranslateTransform(0,34);g.ScaleTransform(.87f,.87f);bookends();}
                if(i==7){g.TranslateTransform(0,21);field();}
                if(i==8){g.TranslateTransform(0,24);stack();}
                if(i==9)yarn();
                if(i==10)dice();
                if(i==11){g.TranslateTransform(0,25);g.ScaleTransform(.89f,.89f);catalogue();}
                g.Restore(state);
            }
            b.Save(Path.Combine(root,"game/journal/plates.png"),ImageFormat.Png);
        }
    }
}
