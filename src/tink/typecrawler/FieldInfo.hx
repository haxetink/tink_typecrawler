package tink.typecrawler;

import haxe.macro.Expr;
import haxe.macro.Type;

using tink.MacroApi;

typedef FieldAccessInfo = {
  var get(default, never):String;
  var set(default, never):String;
}

class FieldInfo {
  public var name(default, null):String;
  public var pos(default, null):Position;
  public var type(default, null):Type;
  public var access(default, null):FieldAccessInfo;

  public var expr(get, null):Expr;
    function get_expr() return switch expr {
      case null: expr = as(type);
      case v: v;
    }

  public var optional(default, null):Bool;
  public var meta(default, null):Metadata;
  /** The field's documentation, if it has any. **/
  public var doc(default, null):Null<String>;

  var gen:Generator.GenType;

  public function as(type:Type):Expr
    return gen(type, pos);

  public function new(o:{ var name(default, never):String; var pos(default, never):Position; var type(default, never):Type; @:optional var doc(default, never):Null<String>; }, gen, optional, meta, ?access) {
    this.name = o.name;
    this.pos = o.pos;
    this.type = o.type;
    this.doc = o.doc;
    this.gen = gen;
    this.optional = optional;
    this.meta = meta;
    this.access = switch access {
      case null: DEFAULT_ACCESS;
      default: access;
    }
  }

  static var DEFAULT_ACCESS:FieldAccessInfo = { get: 'default', set: 'never' };

  public function makeOptional()
    return
      if (this.optional) this;
      else new FieldInfo(this, gen, true, meta, access);

  static public function fieldAccess(c:ClassField):FieldAccessInfo
    return switch c.kind {
      case FVar(read, write):
        { get: read.accessToName(true), set: write.accessToName(false) };
      default:
        { get: 'default', set: 'never' };
    }

  static public function ofClassField(f:ClassField, gen)
    return new FieldInfo(f, gen, f.meta.has(':optional'), f.meta.get(), fieldAccess(f));

}