package cases;

import haxe.macro.Expr;
import tink.unit.Assert.*;

#if macro
import tink.typecrawler.FieldInfo;
using tink.MacroApi;
#end

class FieldDocTest {
  public function new() {}

  public function anon() {
    return assert(docs('cases.FieldDocTest.Documented') == 'name=The name.;size=null');
  }

  public function inlinedEnumArg() {
    return assert(docs('cases.FieldDocTest.Shape') == 'radius=In meters.');
  }

  macro static function docs(type:String) {
    final gen = new FieldDocGen();
    tink.typecrawler.Crawler.crawl(haxe.macro.Context.getType(type), (macro null).pos, gen);
    return macro $v{gen.seen.join(';')};
  }
}

#if macro
class FieldDocGen extends Gen {
  public final seen = [];
  override function wrap(placeholder:Expr, ct:ComplexType):Function
    return placeholder.func();
  override function string():Expr return macro null;
  override function int():Expr return macro null;
  override function float():Expr return macro null;
  override function anon(fields:Array<FieldInfo>, ct:ComplexType):Expr {
    for (f in fields) seen.push('${f.name}=${f.doc == null ? null : StringTools.trim(f.doc)}');
    return macro null;
  }
  override function enm(constructors:Array<tink.typecrawler.Generator.EnumConstructor>, ct:ComplexType, pos:Position, gen:tink.typecrawler.Generator.GenType):Expr {
    for (c in constructors) for (f in c.fields)
      seen.push('${f.name}=${f.doc == null ? null : StringTools.trim(f.doc)}');
    return macro null;
  }
}
#end

typedef Documented = {
  /** The name. **/
  final name:String;
  final size:Int;
}

enum Shape {
  Circle(circle:{
    /** In meters. **/
    final radius:Float;
  });
}
