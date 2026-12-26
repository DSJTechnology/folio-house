// Folio House. Original procedural illustrations and bound journal materials.
// Run tools/journal_art.ps1. All lengths below are drawing points in the authoring frame.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.IO;
public static class JournalArt {
    static Graphics g;
    static Bitmap plate;
    static string root;
    static Random r = new Random(117);
    static Color C(string s){return ColorTranslator.FromHtml("#"+s);}
    static Color paper=C("f4e7c8"), green=C("163e33"), plum=C("873d37"), gold=C("e6c17e"), ink=C("323329");
    static Color A(Color c,int a){return Color.FromArgb(a,c);}
    static float sin(float a){return (float)Math.Sin(a);}
    static float cos(float a){return (float)Math.Cos(a);}
    static float rand(){return (float)r.NextDouble();}
    static void begin(int w,int h,int scale=1){
        plate=new Bitmap(w*scale,h*scale,PixelFormat.Format32bppArgb);g=Graphics.FromImage(plate);
        g.SmoothingMode=SmoothingMode.AntiAlias;g.ScaleTransform(scale,scale);
        g.TextRenderingHint=System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
    }
    static void save(string name){
        g.Dispose();plate.Save(Path.Combine(root,name+".png"),ImageFormat.Png);plate.Dispose();
    }
    static void bar(float x,float y,float w,float h,Color c){
        using(var b=new SolidBrush(c))g.FillRectangle(b,x,y,w,h);
    }
    static void box(float x,float y,float w,float h,Color c,float thick=1){
        using(var p=new Pen(c,thick))g.DrawRectangle(p,x,y,w,h);
    }
    static void line(float x,float y,float x2,float y2,Color c,float thick=1){
        using(var p=new Pen(c,thick))g.DrawLine(p,x,y,x2,y2);
    }
    static void oval(float x,float y,float w,float h,Color c,float thick=0){
        if(thick==0){using(var b=new SolidBrush(c))g.FillEllipse(b,x,y,w,h);}
        else {using(var p=new Pen(c,thick))g.DrawEllipse(p,x,y,w,h);}
    }
    static void text(float x,float y,float size,string s,Color color,bool center=false,string font="Georgia",FontStyle style=FontStyle.Regular){
        using(var f=new Font(font,size,style,GraphicsUnit.Pixel))
        using(var b=new SolidBrush(color))
        using(var fmt=new StringFormat()){if(center)fmt.Alignment=StringAlignment.Center;g.DrawString(s,f,b,x,y,fmt);}
    }
    static void fernLeaf(float x,float y,float a,float len,float depth,Color color){
        var state=g.Save();g.TranslateTransform(x,y);g.RotateTransform(a);
        using(var cut=new GraphicsPath()){
            cut.AddBezier(0,0,len*.22f,-depth,len*.77f,-depth*.14f,len,-depth*.72f);
            cut.AddBezier(len,-depth*.72f,len*.49f,depth*.42f,len*.15f,depth*.46f,0,0);
            using(var b=new SolidBrush(A(color,170)))g.FillPath(b,cut);
            using(var p=new Pen(color,.6f))g.DrawPath(p,cut);
        }
        using(var p=new Pen(color,.9f))g.DrawBezier(p,0,0,len*.3f,-depth*.24f,len*.62f,.12f*depth,len,-depth*.72f);
        if(len>12){
            for(float u=.1f;u<.94f;u+=.09f){
                float v=(float)Math.Pow(u,3)*(-depth*.72f);
                line(u*len,v,(u+.14f)*len,v-depth*.46f*(1-u),color,.47f);
                line(u*len,v,(u+.14f)*len,v+depth*.4f*(1-u),color,.47f);
            }
        }
        g.Restore(state);
    }
    static void fern(float x,float y,float a,float scale,Color color){
        var state=g.Save();g.TranslateTransform(x,y);g.RotateTransform(a);g.ScaleTransform(scale,scale);
        for(int i=0;i<63;i++){
            float u=i/63f,v=u+1f/63;
            line(26*u*u+8*sin(u*3),-195*u,26*v*v+8*sin(v*3),-195*v,color,2.8f-u*2.15f);
        }
        for(int i=0;i<29;i++){
            float t=.14f+i*.0292f,xx=26*t*t+8*sin(t*3),yy=-195*t;
            float len=(float)Math.Pow(sin(t*(float)Math.PI),.83f)*(59-25*t)+1;
            float angle=-7-50*t+rand()*9;
            if(i%2==0)angle=-180-angle+21;
            fernLeaf(xx,yy,angle,len*(.89f+rand()*.2f),len*.18f+1.1f,color);
        }
        fernLeaf(25,-190,-80,20,5,color);
        g.Restore(state);
    }
    static void crest(float x,float y,float scale,Color c){
        var state=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(scale,scale);
        oval(-120,-120,240,240,c,1.25f);oval(-116,-116,232,232,c,.68f);
        for(int i=0;i<96;i++){
            float a=i*(float)Math.PI/48, d=(i%6==0?4:1.3f);
            line(124*cos(a),124*sin(a),(124+d)*cos(a),(124+d)*sin(a),c,1);
        }
        fern(6,76,-47,.576f,c);fern(6,81,40,.637f,c);fern(-3,76,-5,.888f,c);
        for(int i=-1;i<=1;i+=2){
            using(var p=new Pen(c,2f))g.DrawBezier(p,0,82,24*i,65,60*i,67,68*i,59);
            for(int j=0;j<6;j++)using(var p=new Pen(c,.8f))g.DrawBezier(p,0,85+j*2,24*i,68+j*2,60*i,70+j*2,68*i,62+j*2);
            line(68*i,60,68*i,74,c,1.3f);
        }
        g.Restore(state);
    }
    static void study(){
        begin(1480,820);
        g.Clear(C("41312a"));
        bar(38,44,426,716,green);
        box(55,61,392,682,gold,1.5f);box(60,66,382,672,gold,.7f);
        crest(249,203,.78f,gold);
        text(249,338,65,"Folio House",paper,true,"Baskerville Old Face");
        text(249,424,15,"R E S T O R A T I O N    J O U R N A L",gold,true,"Segoe UI");
        text(249,509,26,"Begin restoration",paper,true);
        text(249,567,26,"Options",gold,true);
        text(249,625,26,"Quit",gold,true);
        bar(508,48,926,618,green);
        bar(525,64,892,586,paper);line(970,65,970,648,A(ink,65),6);
        text(572,99,16,"I    /   P R O J E C T S",plum,false,"Segoe UI",FontStyle.Bold);
        line(574,132,920,132,plum);
        text(572,156,35,"Sounding Hall",green);
        text(572,220,22,"Our first room",ink,false,"Georgia",FontStyle.Italic);
        for(int i=0;i<5;i++){
            line(572,298+51*i,920,298+51*i,A(ink,65));
            oval(580,276+51*i,10,10,plum,1);
            line(618,281+51*i,814+i*12,281+51*i,A(ink,150),5);
        }
        fern(1215,352,9,1.14f,green);fern(1215,352,-35,.94f,green);fern(1215,352,-64,.75f,green);
        text(1194,407,16,"E S T A T E   C O P Y",plum,true,"Segoe UI",FontStyle.Bold);
        text(1194,473,25,"A letter from home",ink,true,"Georgia",FontStyle.Italic);
        text(1194,596,14,"2",ink,true);
        text(743,596,14,"1",ink,true);
        for(int i=0;i<7;i++)bar(1408,103+64*i,44,49,i==1?plum:gold);
        text(518,704,21,"Folio House    /    Study for a bound ledger, fern device & tracery",paper);
        save("art/journal_study");
    }
    public static void Draw(string path){
        root=path;study();textures();
    }

    static int bite(float val){return val>255?255:val<0?0:(int)val;}
    static float lerp(float a,float b,float u){return a+(b-a)*u;}
    static float hash(int x,int y){
        uint s=(uint)(x*1143431+y*2119517);s=(s<<13)^s;
        return ((s*(s*s*15731+789221)+1376312589) & 0x7fffffff)/1073741824f-1;
    }
    static float noise(float x,float y){
        int i=(int)Math.Floor(x),j=(int)Math.Floor(y);
        float u=x-i,v=y-j;u=u*u*(3-2*u);v=v*v*(3-2*v);
        return lerp(lerp(hash(i,j),hash(i+1,j),u),lerp(hash(i,j+1),hash(i+1,j+1),u),v);
    }
    static float leather(float x,float y){
        x=x*.18f+noise(x/14,y/12)*.32f;y=y*.24f+noise(x/2,y/14)*.37f;
        int a=(int)x,b=(int)y;
        float first=99,second=99;
        for(int i=a-1;i<=a+1;i++)for(int j=b-1;j<=b+1;j++){
            float dx=x-i-.5f-hash(i,j)*.45f,dy=y-j-.5f-hash(j-12,i+19)*.45f;
            float d=dx*dx+dy*dy;
            if(d<first){second=first;first=d;}else if(d<second)second=d;
        }
        return Math.Min(1,(second-first)*3f)*1.3f-first-.2f;
    }
    static void grain(bool skin,int spread=0){
        var area=new Rectangle(0,0,plate.Width,plate.Height);
        var data=plate.LockBits(area,ImageLockMode.ReadWrite,PixelFormat.Format32bppArgb);
        byte[] pixels=new byte[data.Stride*data.Height]; Marshal.Copy(data.Scan0,pixels,0,pixels.Length);
        for(int y=0;y<area.Height;y++)for(int x=0;x<area.Width;x++){
            int offset=y*data.Stride+x*4;if(pixels[offset+3]<1)continue;
            float u=x/(float)area.Width,v=y/(float)area.Height;
            float value=hash(x,y)*7+noise(x/2f,y/2f)*5+noise(x/19f,y/19f)*3+noise(x/80f,y/80f)*4;
            if(skin){
                value+=leather(x,y)*13f+sin(u*3.14f+v)*10+hash(y,x)*4-9;
            } else {
                value+=2*hash(x/16,y)+hash(y/18,x)+noise(x/5f,y/5f)*4;
                float edge=Math.Min(Math.Min(u,1-u),Math.Min(v,1-v));
                value-=(float)Math.Exp(-edge*34)*(20+20*noise(x/34f,y/43f));
                if(spread>0){
                    float d=Math.Abs(u-.5f);
                    value+=(float)(-Math.Exp(-d*44)*83-Math.Exp(-d*340)*40+Math.Exp(-Math.Abs(d-.085f)*39)*7);
                }
            }
            pixels[offset]=(byte)bite(pixels[offset]+value*(skin?1:1.26f));
            pixels[offset+1]=(byte)bite(pixels[offset+1]+value);
            pixels[offset+2]=(byte)bite(pixels[offset+2]+value*(skin?1:.82f));
        }
        Marshal.Copy(pixels,0,data.Scan0,pixels.Length);plate.UnlockBits(data);
    }
    static void corner(float x,float y,float a){
        var state=g.Save();g.TranslateTransform(x,y);g.RotateTransform(a);
        Color c=A(gold,235);
        for(int i=0;i<2;i++){
            using(var p=new Pen(c,1f)){
                g.DrawBezier(p,0,0,30,32,52,-10,81,0);
                g.DrawBezier(p,0,0,16,22,54,21,61,2);
                g.DrawArc(p,12,-6,18,18,11,210);
                g.DrawArc(p,18,0,12,12,8,220);
            }
            fernLeaf(4,3,19,19,5,c);fernLeaf(28,11,-28,24,8,c);
            oval(20,4,4,4,c);oval(60,0,4,4,c);
            for(int j=0;j<7;j++)oval(30+j*4,13+2*sin(j*.5f),1.6f,1.6f,c);
            g.RotateTransform(90);g.ScaleTransform(1,-1);
        }
        oval(-3,-3,6,6,gold);fernLeaf(2,3,47,33,7,gold);g.Restore(state);
    }
    static void shadow(float x,float y,float w,float h,float soft=1){
        for(int i=18;i>=1;i--){
            float d=i*soft;bar(x-d,y-d+3,w+d*2,h+d*2,A(Color.Black,(int)((19-i)*1.52f)));
        }
    }
    static void cover(){
        begin(540,800,2);shadow(23,22,494,752);
        bar(21,20,498,752,C("a9834a"));bar(22,19,496,752,C("c39e68"));
        for(int i=0;i<12;i++)bar(22,757+i,493,1,A(C("40261b"),(int)(rand()*150)));
        bar(16,14,499,748,C("153931"));grain(true);
        for(int i=0;i<8;i++){
            line(16,14+i,512,14+i,A(Color.White,50-i*6),1.2f);
            line(515-i,17,515-i,756,A(Color.Black,115-i*14),1.2f);
            line(16,761-i,513,761-i,A(Color.Black,86-i*10),1.2f);
            line(16+i,14,16+i,761,A(Color.Black,76-i*9),1.2f);
        }
        for(int i=0;i<=43;i++){
            line(16+i,18,16+i,755,A(i<30?Color.White:Color.Black,(int)(Math.Abs(sin(i*.10471976f))*(i<30?26:104))),1.1f);
        }
        for(int i=0;i<4;i++){
            float y=66+i*207;
            for(int j=0;j<=22;j++)bar(18,y+j,28,1,A(j<9?Color.White:Color.Black,(int)(Math.Abs(sin(j*.348f))*(j<9?36:50))));
            line(19,y+4,45,y+4,A(gold,180));line(19,y+14,45,y+14,A(gold,176));
        }
        box(70,39,421,698,A(gold,200),1.3f);box(74,43,413,690,A(gold,150),.8f);
        corner(74,43,0);corner(487,43,90);corner(487,733,180);corner(74,733,-90);
        crest(281,183,.814f,A(Color.Black,200));crest(281,182,.814f,gold);
        line(159,398,266,398,A(gold,170));line(296,398,403,398,A(gold,170));
        oval(278,395,6,6,gold,1);oval(271,397,2,2,gold);oval(289,397,2,2,gold);
        save("game/journal/cover");
    }
    static void book(){
        begin(1280,810,2); shadow(22,22,1236,756);
        bar(22,20,1236,757,C("163b31"));
        box(24,22,1230,753,A(gold,140),1);box(29,27,1221,744,A(gold,170),1.2f);
        for(int i=0;i<76;i++){
            float x=508+i,y=754;bar(x,y,1,49-Math.Min(i,76-i)*.5f,A(C("852c28"),(int)(160+90*rand())));
        }
        for(int i=0;i<14;i++){
            float w=1193-i*1.44f+rand(),h=713-i*.84f,x=640-w*.5f,y=443-h*.55f-i*1.7f;
            bar(x,y,w,h,C("e7d5ad"));box(x,y,w,h,A(C("5a381d"),(int)(48+rand()*166)),.95f);
        }
        float L=56,T=35,W=1168,H=702;
        bar(L,T,W,H,C("f1e3c3"));
        box(L,T,W,H,C("8b6e4c"),.6f);
        for(int i=0;i<21;i++){
            bar(L+i,T,1,H,A(C("b57431"),(21-i)*3));bar(L+W-i,T,1,H,A(C("b57431"),(21-i)*3));
            bar(L,T+i,W,1,A(C("ba7a3a"),(21-i)*3));bar(L,T+H-i,W,1,A(C("ba7a3a"),(21-i)*3));
        }
        for(int i=0;i<1300;i++){
            float x=rand()*W+L,y=rand()*H+T;
            if(rand()>.08f&&x>L+58&&x<L+W-58&&y>T+68&&y<T+H-68)continue;
            float d=rand()*rand()*4+.4f;oval(x,y,d,d*.75f,A(C("a66c34"),(int)(rand()*50)));
        }
        grain(false,1);
        for(int i=0;i<8;i++){float y=56+i*90;line(640,y,640,y+27,A(C("f0d7ad"),160),1.2f);}
        save("game/journal/book");
    }
    static void ticket(){
        begin(322,98,3);
        using(var shape=new GraphicsPath()){
            shape.AddLines(new PointF[]{new PointF(7,0),new PointF(315,0),new PointF(322,7),new PointF(322,91),new PointF(315,98),new PointF(7,98),new PointF(0,91),new PointF(0,58)});
            shape.AddArc(-9,40,18,18,90,-180);shape.AddLine(0,40,0,7);shape.CloseFigure();
            using(var b=new SolidBrush(C("f3dfbd")))g.FillPath(b,shape);
            using(var p=new Pen(C("855a37"),.9f))g.DrawPath(p,shape);
        }
        grain(false);
        line(22,7,314,7,A(ink,140));line(22,91,314,91,A(ink,168));line(22,7,22,91,A(ink,174));
        save("game/journal/ticket");
    }
    static void textures(){
        cover();book();ticket();begin(320,240,2);
        fern(140,228,29,1.18f,Color.White);fern(143,223,-15,1.03f,Color.White);fern(154,209,-52,.82f,Color.White);
        save("game/journal/fern");
        begin(262,262,2);crest(131,131,1,Color.White);save("game/journal/crest");
    }
}
