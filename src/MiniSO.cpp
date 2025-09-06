#include "MiniSO.h"

MiniSO::MiniSO() { cacheIndex = 0; RVIRT_ENABLED = false; }

void MiniSO::begin(bool rvirtEnabled) {
  RVIRT_ENABLED = rvirtEnabled;
  for(int i=0;i<10;i++) { RCache[i].key=""; RCache[i].value=""; }
  Serial.println("MiniSO Library Initialized");
}

long MiniSO::evaluateExpression(String expr) {
  expr.replace(" ","");
  long result=0; char op='+'; String num="";
  for(unsigned int i=0;i<expr.length();i++) {
    char c=expr[i];
    if(c>='0' && c<='9') num+=c;
    if((c<'0' || c>'9')||i==expr.length()-1){
      if(num.length()>0){ long n=num.toInt();
        if(op=='+') result+=n;
        else if(op=='-') result-=n;
        else if(op=='*') result*=n;
        else if(op=='/') result/=n;
        num="";
      }
      op=c;
    }
  }
  return result;
}

long MiniSO::Vcalc(String expr){
  long val=evaluateExpression(expr);
  String display=expr+" = "+String(val);
  if(RVIRT_ENABLED) display+=" (feedback) (feedback)";
  addToCache(expr,String(val));
  Serial.println(display);
  return val;
}

long MiniSO::Ncalc(String expr){
  long val=evaluateExpression(expr);
  addToCache(expr,String(val));
  Serial.println(expr+" = "+String(val));
  return val;
}

void MiniSO::addToCache(String key, String value){
  RCache[cacheIndex].key=key;
  RCache[cacheIndex].value=value;
  cacheIndex=(cacheIndex+1)%10;
}

void MiniSO::listCache(){
  Serial.println("=== RCache ===");
  for(int i=0;i<10;i++){
    if(RCache[i].key!=""){
      Serial.print(RCache[i].key); Serial.print(" = "); Serial.println(RCache[i].value);
    }
  }
}

void MiniSO::clearCache(){
  for(int i=0;i<10;i++){ RCache[i].key=""; RCache[i].value=""; }
  cacheIndex=0;
  Serial.println("RCache limpo!");
}
