#ifndef MiniSO_h
#define MiniSO_h

#include <Arduino.h>

class MiniSO {
  public:
    MiniSO();
    void begin(bool rvirtEnabled = false);
    long Vcalc(String expr);
    long Ncalc(String expr);
    void addToCache(String key, String value);
    void listCache();
    void clearCache();
  private:
    struct CacheItem { String key; String value; };
    CacheItem RCache[10];
    int cacheIndex;
    bool RVIRT_ENABLED;
    long evaluateExpression(String expr);
};

#endif
