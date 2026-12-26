// Qt Widgets. With VERSUS_GL=1 the drawing scenes use an OpenGL widget, otherwise Qt's usual way on the processor.
#include <QtWidgets>
#include <QtOpenGLWidgets/QOpenGLWidget>
#include "common.h"
static const char*who="qt";
static QColor col(int i){return QColor(cr(i),cg(i),120);}
struct Scene{QPixmap cat{"cat.png"};QFont font;QVector<QPainter::PixmapFragment> fr;QVector<QPointF> pts;
  void paint(QPainter&p){
    p.fillRect(0,0,W,H,QColor(30,30,40));p.setFont(font);
    if(kind=="pictures"){fr.resize(N);for(int i=0;i<N;i++)fr[i]=QPainter::PixmapFragment::create({px(i,32)+16,py(i,32)+16},QRectF(0,0,cat.width(),cat.height()),32.0/cat.width(),32.0/cat.height());p.drawPixmapFragments(fr.data(),N,cat);}
    else if(kind=="boxes")for(int i=0;i<N;i++)p.fillRect(QRectF(px(i,12),py(i,12),12,12),col(i));
    else if(kind=="round"){p.setRenderHint(QPainter::Antialiasing);p.setPen(Qt::NoPen);for(int i=0;i<N;i++){p.setBrush(col(i));p.drawRoundedRect(QRectF(px(i,48),py(i,24),48,24),6,6);}}
    else if(kind=="circles"){p.setRenderHint(QPainter::Antialiasing);p.setPen(Qt::NoPen);for(int i=0;i<N;i++){p.setBrush(col(i));p.drawEllipse(QRectF(px(i,16),py(i,16),16,16));}}
    else if(kind=="lines"){p.setRenderHint(QPainter::Antialiasing);for(int i=0;i<N;i++){float x=px(i,80)+40,y=py(i,30);p.setPen(QPen(col(i),2));p.drawLine(QPointF(x,y),QPointF(x+40-i%80,y+30));}}
    else if(kind=="letters"){p.setPen(Qt::white);for(int k=0;k<N/40;k++)p.drawText(QPointF(px(k,330),py(k,20)+15),QString::fromLatin1(line40(k)));}
    else if(kind=="mixed"){p.setPen(Qt::white);for(int i=0;i<N;i++){float x=px(i,80),y=py(i,32);if(i%3==0)p.drawPixmap(QRectF(x,y,32,32),cat,QRectF(cat.rect()));else if(i%3==1)p.fillRect(QRectF(x,y,12,12),col(i));else p.drawText(QPointF(x,y+15),QString::asprintf("Item %05d",(i+frame_no)%100000));}}
    else if(kind=="boxtext"){p.setPen(Qt::white);for(int i=0;i<N;i++){float x=px(i,76),y=py(i,24);p.fillRect(QRectF(x,y,76,24),col(i));p.drawText(QPointF(x+8,y+18),QString::asprintf("B %05d",(i+frame_no)%100000));}}
    else if(kind=="chart"){pts.resize(N);for(int i=0;i<N;i++)pts[i]={double(i)*W/N,H/2+(i*7919LL%1000-500)*0.3*((frame_no%50)/50.0+0.5)};p.setPen(QColor(100,190,255));p.drawPolyline(pts.data(),N);}
  }};
static Scene*scene;
// Counts what was really painted, so that a hidden window isn't taken for a fast one.
static int painted=0;struct Count:QObject{bool eventFilter(QObject*,QEvent*e)override{if(e->type()==QEvent::Paint)painted++;return false;}};
struct Raster:QWidget{void paintEvent(QPaintEvent*)override{QPainter p(this);scene->paint(p);}};
struct Gl:QOpenGLWidget{void paintGL()override{QPainter p(this);scene->paint(p);}};
struct Rows:QAbstractTableModel{int c;Rows(int c):c(c){}int rowCount(const QModelIndex&)const override{return N;}int columnCount(const QModelIndex&)const override{return c;}
  QVariant data(const QModelIndex&i,int r)const override{if(r!=Qt::DisplayRole)return {};return c==1?QString::asprintf("Name of row %d",i.row()):QString::asprintf("Cell %d of %d",i.column(),i.row());}};
// A note of the board: a round box with a text that is laid out once.
struct Note:QGraphicsItem{QColor c;QStaticText s;QFont f;
  Note(QString t,QColor c,QFont f):c(c),f(f){s.setTextWidth(144);QTextOption o;o.setWrapMode(QTextOption::WordWrap);s.setTextOption(o);s.setText(t);}
  QRectF boundingRect()const override{return QRectF(0,0,160,100);}
  void paint(QPainter*p,const QStyleOptionGraphicsItem*,QWidget*)override{p->setPen(Qt::NoPen);p->setBrush(c);p->drawRoundedRect(QRectF(0,0,160,100),5,5);p->setFont(f);p->setPen(QColor(40,36,30));p->drawStaticText(8,8,s);}};
int main(int n,char**v){
  arguments(n,v);bool gl=getenv("VERSUS_GL");if(gl)who="qt-gl";
  QSurfaceFormat f;f.setSwapInterval(0);QSurfaceFormat::setDefaultFormat(f);
  QApplication app(n,v);int id=QFontDatabase::addApplicationFont("font.ttf");QFont font(QFontDatabase::applicationFontFamilies(id).value(0));font.setPixelSize(16);
  Scene s;s.font=font;scene=&s;QWidget*w=nullptr;std::function<void()> next=[]{};
  if(kind=="list"){auto*l=new QListView;l->setFont(font);l->setUniformItemSizes(true);l->setModel(new Rows(1));l->setVerticalScrollMode(QAbstractItemView::ScrollPerItem);w=l;next=[l]{l->verticalScrollBar()->setValue(frame_no*3%std::max(1,N-60));};}
  else if(kind=="table"){auto*l=new QTableView;l->setFont(font);l->verticalHeader()->hide();l->verticalHeader()->setSectionResizeMode(QHeaderView::Fixed);l->horizontalHeader()->setDefaultSectionSize(W/5-5);l->setModel(new Rows(5));w=l;next=[l]{l->verticalScrollBar()->setValue(frame_no*3%std::max(1,N-60));};}
  else if(kind=="text"||kind=="type"){auto*l=new QPlainTextEdit;l->setFont(font);QString t;for(int i=0;i<N;i++)t+=QString("Line %1 of a longer text with some words\n").arg(i);l->setPlainText(t);w=l;
    if(kind=="text")next=[l]{l->verticalScrollBar()->setValue(frame_no*3%std::max(1,N-60));};else next=[l]{QKeyEvent k(QEvent::KeyPress,Qt::Key_A,Qt::NoModifier,"a");QApplication::sendEvent(l,&k);};}
  else if(kind=="buttons"||kind=="still"||kind=="few"){w=new QWidget;std::vector<QPushButton*> b;for(int i=0;i<N;i++){auto*q=new QPushButton(w);q->setFont(font);q->setGeometry(8+i%15*84,8+i/15*28,76,24);b.push_back(q);}next=[b]{for(int i=0;i<N;i++){int k=kind=="buttons"?frame_no:kind=="few"&&i/15%10==3?1000+frame_no%9000:1000;b[i]->setText(QString::asprintf("B %d %d",i,k));}};}
  else if(kind=="form"){w=new QWidget;std::vector<QPushButton*> b;std::vector<QSlider*> sl;for(int i=0;i<N;i++){auto*q=new QPushButton(w);q->setFont(font);q->setGeometry(8,8+i*28,380,24);b.push_back(q);auto*e=new QLineEdit("A name",w);e->setFont(font);e->setGeometry(396,8+i*28,380,24);auto*z=new QSlider(Qt::Horizontal,w);z->setRange(0,100);z->setGeometry(784,8+i*28,380,24);sl.push_back(z);}
    next=[b,sl]{for(int i=0;i<N;i++){b[i]->setText(QString::asprintf("Button %d %d",i,frame_no));sl[i]->setValue(frame_no%10*10);}};}
  else if(kind=="board"){auto*c=new QGraphicsScene;c->setItemIndexMethod(QGraphicsScene::NoIndex);QFont f=font;f.setPixelSize(13);
    for(int i=0;i<N;i++){double x=i%32*200,y=i/32*140;auto*m=new Note(QString("Note number %1 with some words that break into lines").arg(i),QColor(250-i%4*25,224,120),f);m->setPos(x,y);c->addItem(m);
      if(i%32<31){x+=160;y+=50;QPainterPath h(QPointF(x,y));h.cubicTo(x+30,y,x+10,y,x+33,y);auto*l=c->addPath(h,QPen(QColor(140,140,150),2));l->setZValue(-1);QPolygonF t;t<<QPointF(x+40,y)<<QPointF(x+32,y-5)<<QPointF(x+32,y+5);c->addPolygon(t,Qt::NoPen,QColor(140,140,150))->setZValue(-1);}}
    auto*g=new QGraphicsView(c);if(gl)g->setViewport(new QOpenGLWidget);g->setRenderHint(QPainter::Antialiasing);g->setBackgroundBrush(QColor(30,30,40));g->setViewportUpdateMode(QGraphicsView::FullViewportUpdate);g->setHorizontalScrollBarPolicy(Qt::ScrollBarAlwaysOff);g->setVerticalScrollBarPolicy(Qt::ScrollBarAlwaysOff);
    c->setSceneRect(-1000,-1000,9000,7000);double z=std::min(W/6400.0,H/4480.0);g->scale(z,z);w=g;next=[g]{g->centerOn(3200+step()*4,2240);};}
  else if(gl)w=new Gl;else w=new Raster;
  w->setFixedSize(W,H);w->show();for(int i=0;i<20;i++){app.processEvents();QThread::msleep(5);}
  {double r=w->devicePixelRatioF();size_is(int(W*r+.5),int(H*r+.5));}
  auto*area=qobject_cast<QAbstractScrollArea*>(w);
  (area?area->viewport():w)->installEventFilter(new Count);
  while(!measured(who)){next();if(area)area->viewport()->repaint();else w->repaint();app.processEvents();
    if(look_now()){auto*g=qobject_cast<QOpenGLWidget*>(w);QImage m=(g?g->grabFramebuffer():w->grab().toImage()).convertToFormat(QImage::Format_ARGB32);save_look(m.width(),m.height(),m.constBits(),m.bytesPerLine(),true,false);}}
  if(painted<frame_no*9/10)printf("NOT PAINTED: %d of %d frames\n",painted,frame_no);
}
