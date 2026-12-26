// Qt Widgets.
#include <QtWidgets>
#include "app.h"
static bool painted=false;struct Look:QObject{bool eventFilter(QObject*,QEvent*e)override{if(e->type()==QEvent::Paint)painted=true;return false;}};
int main(int n,char**v){
  QApplication app(n,v);QWidget w;auto*all=new QVBoxLayout(&w);int clicks=0;auto*text=new QLabel("Clicked 0 times");auto*name=new QLineEdit;name->setPlaceholderText("A name");auto*button=new QPushButton("Click me");
  all->addWidget(text);all->addWidget(name);all->addWidget(button);all->addStretch();w.setWindowTitle("App");w.resize(480,320);name->setFocus();name->installEventFilter(new Look);
  QObject::connect(button,&QPushButton::clicked,[&]{text->setText(QString("Clicked %1 times").arg(++clicks));});QObject::connect(name,&QLineEdit::textChanged,[]{shows=true;painted=false;});
  bool open=true;QObject::connect(&app,&QApplication::lastWindowClosed,[&]{open=false;});w.show();
  // Painting and handing the picture to Windows happen in one go, so both are done when the text box was painted.
  while(open){app.processEvents(QEventLoop::WaitForMoreEvents);if(painted&&shows)shown();}
  say();
}
