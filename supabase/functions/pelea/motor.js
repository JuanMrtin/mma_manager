globalThis.self = globalThis;
(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){B.il(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)B.c(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=B.dQ(b)
return new s(c,this)}:function(){if(s===null)s=B.dQ(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=B.dQ(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
dV(a,b,c,d){return{i:a,p:b,e:c,x:d}},
dS(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.dT==null){B.i4()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw B.e(B.ej("Return interceptor for "+B.l(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.d_
if(o==null)o=$.d_=B.dj(n)
p=q[o]}if(p!=null)return p
p=B.ia(a)
if(p!=null)return p
if(typeof a=="function")return A.bi
s=Object.getPrototypeOf(a)
if(s==null)return A.aA
if(s===Object.prototype)return A.aA
if(typeof q=="function"){o=$.d_
if(o==null)o=$.d_=B.dj(n)
Object.defineProperty(q,o,{value:A.a_,enumerable:false,writable:true,configurable:true})
return A.a_}return A.a_},
ft(a,b){if(a<0||a>4294967295)throw B.e(B.aK(a,0,4294967295,"length",null))
return J.fv(new Array(a),b)},
fu(a,b){if(a<0)throw B.e(B.dw("Length must be a non-negative integer: "+a,null))
return B.c(new Array(a),b.i("f<0>"))},
fv(a,b){var s=B.c(a,b.i("f<0>"))
s.$flags=1
return s},
fw(a,b){var s=t.W
return J.fg(s.a(a),s.a(b))},
e8(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
fx(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.e8(r))break;++b}return b},
fy(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return B.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.e8(q))break}return b},
ay(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aW.prototype
return J.bK.prototype}if(typeof a=="string")return J.ae.prototype
if(a==null)return J.aX.prototype
if(typeof a=="boolean")return J.bJ.prototype
if(Array.isArray(a))return J.f.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.b0.prototype
if(typeof a=="bigint")return J.aZ.prototype
return a}if(a instanceof B.m)return a
return J.dS(a)},
bu(a){if(typeof a=="string")return J.ae.prototype
if(a==null)return a
if(Array.isArray(a))return J.f.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.b0.prototype
if(typeof a=="bigint")return J.aZ.prototype
return a}if(a instanceof B.m)return a
return J.dS(a)},
eS(a){if(a==null)return a
if(Array.isArray(a))return J.f.prototype
if(typeof a!="object"){if(typeof a=="function")return J.af.prototype
if(typeof a=="symbol")return J.b0.prototype
if(typeof a=="bigint")return J.aZ.prototype
return a}if(a instanceof B.m)return a
return J.dS(a)},
hZ(a){if(typeof a=="number")return J.aF.prototype
if(typeof a=="string")return J.ae.prototype
if(a==null)return a
if(!(a instanceof B.m))return J.aq.prototype
return a},
i_(a){if(typeof a=="string")return J.ae.prototype
if(a==null)return a
if(!(a instanceof B.m))return J.aq.prototype
return a},
ak(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.ay(a).a0(a,b)},
bv(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||B.i8(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.bu(a).n(a,b)},
ff(a,b){return J.i_(a).aJ(a,b)},
fg(a,b){return J.hZ(a).a3(a,b)},
fh(a,b){return J.eS(a).Y(a,b)},
a1(a){return J.ay(a).gB(a)},
bw(a){return J.eS(a).gD(a)},
dv(a){return J.bu(a).gp(a)},
fi(a){return J.ay(a).gV(a)},
bx(a){return J.ay(a).l(a)},
bH:function bH(){},
bJ:function bJ(){},
aX:function aX(){},
b_:function b_(){},
ag:function ag(){},
bR:function bR(){},
aq:function aq(){},
af:function af(){},
aZ:function aZ(){},
b0:function b0(){},
f:function f(a){this.$ti=a},
bI:function bI(){},
cB:function cB(a){this.$ti=a},
al:function al(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aF:function aF(){},
aW:function aW(){},
bK:function bK(){},
ae:function ae(){}},B={dz:function dz(){},
eb(a){return new B.bO("Field '"+a+"' has been assigned during initialization.")},
a8(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
cR(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
dU(a){var s,r
for(s=$.P.length,r=0;r<s;++r)if(a===$.P[r])return!0
return!1},
e7(){return new B.bW("No element")},
bO:function bO(a){this.a=a},
cQ:function cQ(){},
aT:function aT(){},
A:function A(){},
ap:function ap(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
u:function u(a,b,c){this.a=a
this.b=b
this.$ti=c},
W:function W(a,b,c){this.a=a
this.b=b
this.$ti=c},
bg:function bg(a,b,c){this.a=a
this.b=b
this.$ti=c},
aU:function aU(){},
f1(a){var s=B.f0(a)
if(s!=null)return s
return"minified:"+a},
i8(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.da.b(a)},
l(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.bx(a)
return s},
ba(a){var s,r=$.ed
if(r==null)r=$.ed=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
fC(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
if(3>=r.length)return B.a(r,3)
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
bS(a){var s,r,q,p
if(a instanceof B.m)return B.O(B.aP(a),null)
s=J.ay(a)
if(s===A.bh||s===A.bj||t.cr.b(a)){r=A.ae(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return B.O(B.aP(a),null)},
ee(a){var s,r,q
if(a==null||typeof a=="number"||B.dN(a))return J.bx(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof B.ac)return a.l(0)
if(a instanceof B.N)return a.bs(!0)
s=$.fe()
for(r=0;r<1;++r){q=s[r].d7(a)
if(q!=null)return q}return"Instance of '"+B.bS(a)+"'"},
D(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((A.f.bp(s,10)|55296)>>>0,s&1023|56320)}throw B.e(B.aK(a,0,1114111,null,null))},
a(a,b){if(a==null)J.dv(a)
throw B.e(B.cd(a,b))},
cd(a,b){var s,r="index"
if(!B.dO(b))return new B.a2(!0,b,r,null)
s=J.dv(a)
if(b<0||b>=s)return B.e6(b,s,a,null,r)
return B.cN(b,r)},
hN(a){return new B.a2(!0,a,null,null)},
e(a){return B.B(a,new Error())},
B(a,b){var s
if(a==null)a=new B.be()
b.dartException=a
s=B.im
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
im(){return J.bx(this.dartException)},
ce(a,b){throw B.B(a,b==null?new Error():b)},
aS(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
B.ce(B.hc(a,b,c),s)},
hc(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new B.bf("'"+s+"': Cannot "+o+" "+l+k+n)},
aR(a){throw B.e(B.a4(a))},
a9(a){var s,r,q,p,o,n
a=B.eY(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=B.c([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new B.cS(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
cT(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
ei(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
dA(a,b){var s=b==null,r=s?null:b.method
return new B.bM(a,r,s?null:b.receiver)},
f2(a){if(a==null)return new B.cL(a)
if(typeof a!=="object")return a
if("dartException" in a)return B.aA(a,a.dartException)
return B.hK(a)},
aA(a,b){if(t.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
hK(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((A.f.bp(r,16)&8191)===10)switch(q){case 438:return B.aA(a,B.dA(B.l(s)+" (Error "+q+")",null))
case 445:case 5007:B.l(s)
return B.aA(a,new B.b9())}}if(a instanceof TypeError){p=$.f4()
o=$.f5()
n=$.f6()
m=$.f7()
l=$.fa()
k=$.fb()
j=$.f9()
$.f8()
i=$.fd()
h=$.fc()
g=p.M(s)
if(g!=null)return B.aA(a,B.dA(B.w(s),g))
else{g=o.M(s)
if(g!=null){g.method="call"
return B.aA(a,B.dA(B.w(s),g))}else if(n.M(s)!=null||m.M(s)!=null||l.M(s)!=null||k.M(s)!=null||j.M(s)!=null||m.M(s)!=null||i.M(s)!=null||h.M(s)!=null){B.w(s)
return B.aA(a,new B.b9())}}return B.aA(a,new B.c0(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new B.bc()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return B.aA(a,new B.a2(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new B.bc()
return a},
dW(a){if(a==null)return J.a1(a)
if(typeof a=="object")return B.ba(a)
return J.a1(a)},
hQ(a){if(typeof a=="number")return A.c.gB(a)
if(a instanceof B.cb)return B.ba(a)
if(a instanceof B.N)return a.gB(a)
return B.dW(a)},
eR(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.F(0,a[s],a[r])}return b},
ho(a,b,c,d,e,f){t.Z.a(a)
switch(B.E(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw B.e(new B.cZ("Unsupported number of arguments for wrapped closure"))},
hR(a,b){var s=a.$identity
if(!!s)return s
s=B.hS(a,b)
a.$identity=s
return s},
hS(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,B.ho)},
fq(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new B.bX().constructor.prototype):Object.create(new B.aB(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=B.e3(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=B.fm(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=B.e3(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
fm(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw B.e("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,B.fk)}throw B.e("Error in functionType of tearoff")},
fn(a,b,c,d){var s=B.e2
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
e3(a,b,c,d){if(c)return B.fp(a,b,d)
return B.fn(b.length,d,a,b)},
fo(a,b,c,d){var s=B.e2,r=B.fl
switch(b?-1:a){case 0:throw B.e(new B.bV("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
fp(a,b,c){var s,r
if($.e0==null)$.e0=B.e_("interceptor")
if($.e1==null)$.e1=B.e_("receiver")
s=b.length
r=B.fo(s,c,a,b)
return r},
dQ(a){return B.fq(a)},
fk(a,b){return B.bt(v.typeUniverse,B.aP(a.a),b)},
e2(a){return a.a},
fl(a){return a.b},
e_(a){var s,r,q,p=new B.aB("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw B.e(B.dw("Field name "+a+" not found.",null))},
dj(a){return v.getIsolateTag(a)},
ia(a){var s,r,q,p,o,n=B.w($.eT.$1(a)),m=$.di[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dp[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=B.ey($.eJ.$2(a,n))
if(q!=null){m=$.di[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dp[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=B.dr(s)
$.di[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.dp[n]=s
return s}if(p==="-"){o=B.dr(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return B.eV(a,s)
if(p==="*")throw B.e(B.ej(n))
if(v.leafTags[n]===true){o=B.dr(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return B.eV(a,s)},
eV(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.dV(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
dr(a){return J.dV(a,!1,null,!!a.$ibL)},
ic(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return B.dr(s)
else return J.dV(s,c,null,null)},
i4(){if(!0===$.dT)return
$.dT=!0
B.i5()},
i5(){var s,r,q,p,o,n,m,l
$.di=Object.create(null)
$.dp=Object.create(null)
B.i3()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.eW.$1(o)
if(n!=null){m=B.ic(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
i3(){var s,r,q,p,o,n,m=A.b_()
m=B.aO(A.b0,B.aO(A.b1,B.aO(A.af,B.aO(A.af,B.aO(A.b2,B.aO(A.b3,B.aO(A.b4(A.ae),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.eT=new B.dl(p)
$.eJ=new B.dm(o)
$.eW=new B.dn(n)},
aO(a,b){return a(b)||b},
fS(a,b){var s,r
for(s=0;s<a.length;++s){r=a[s]
if(!(s<b.length))return B.a(b,s)
if(!J.ak(r,b[s]))return!1}return!0},
hU(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
e9(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw B.e(B.dx("Illegal RegExp pattern ("+String(o)+")",a))},
ih(a,b,c){var s=a.indexOf(b,c)
return s>=0},
eO(a){if(a.indexOf("$",0)>=0)return a.replace(/\$/g,"$$$$")
return a},
eY(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
v(a,b,c){var s
if(typeof b=="string")return B.ik(a,b,c)
if(b instanceof B.aY){s=b.gbl()
s.lastIndex=0
return a.replace(s,B.eO(c))}return B.ij(a,b,c)},
ij(a,b,c){var s,r,q,p
for(s=J.ff(b,a),s=s.gD(s),r=0,q="";s.u();){p=s.gv()
q=q+a.substring(r,p.gb8())+c
r=p.gaL()}s=q+a.substring(r)
return s.charCodeAt(0)==0?s:s},
ik(a,b,c){var s,r,q
if(b===""){if(a==="")return c
s=a.length
for(r=c,q=0;q<s;++q)r=r+a[q]+c
return r.charCodeAt(0)==0?r:r}if(a.indexOf(b,0)<0)return a
if(a.length<500||c.indexOf("$",0)>=0)return a.split(b).join(c)
return a.replace(new RegExp(B.eY(b),"g"),B.eO(c))},
hB(a){var s=a.n(0,0)
s.toString
return s},
eI(a){return a},
ii(a,b,c,d){var s,r,q,p,o,n,m
if(c==null)c=B.hA()
for(s=b.aJ(0,a),s=new B.bh(s.a,s.b,s.c),r=t.F,q=0,p="";s.u();){o=s.d
if(o==null)o=r.a(o)
n=o.b
m=n.index
p=p+B.l(B.eI(A.d.W(a,q,m)))+B.l(c.$1(o))
q=m+n[0].length}s=p+B.l(B.eI(A.d.bV(a,q)))
return s.charCodeAt(0)==0?s:s},
bm:function bm(a){this.a=a},
i:function i(a,b){this.a=a
this.b=b},
au:function au(a,b){this.a=a
this.b=b},
bn:function bn(a){this.a=a},
av:function av(a){this.a=a},
aD:function aD(){},
t:function t(a,b,c){this.a=a
this.b=b
this.$ti=c},
aV:function aV(a,b){this.a=a
this.$ti=b},
bb:function bb(){},
cS:function cS(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
b9:function b9(){},
bM:function bM(a,b,c){this.a=a
this.b=b
this.c=c},
c0:function c0(a){this.a=a},
cL:function cL(a){this.a=a},
ac:function ac(){},
bA:function bA(){},
bB:function bB(){},
bZ:function bZ(){},
bX:function bX(){},
aB:function aB(a,b){this.a=a
this.b=b},
bV:function bV(a){this.a=a},
a5:function a5(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
cH:function cH(a,b){var _=this
_.a=a
_.b=b
_.d=_.c=null},
ao:function ao(a,b){this.a=a
this.$ti=b},
b5:function b5(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
b3:function b3(a,b){this.a=a
this.$ti=b},
b4:function b4(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
b1:function b1(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
dl:function dl(a){this.a=a},
dm:function dm(a){this.a=a},
dn:function dn(a){this.a=a},
N:function N(){},
at:function at(){},
ai:function ai(){},
aY:function aY(a,b){var _=this
_.a=a
_.b=b
_.e=_.d=_.c=null},
c8:function c8(a){this.b=a},
c1:function c1(a,b,c){this.a=a
this.b=b
this.c=c},
bh:function bh(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
bY:function bY(a,b){this.a=a
this.c=b},
c9:function c9(a,b,c){this.a=a
this.b=b
this.c=c},
ca:function ca(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ha(a,b,c){if(a>>>0!==a||a>=c)throw B.e(B.cd(b,a))},
b7:function b7(){},
aI:function aI(){},
b6:function b6(){},
bP:function bP(){},
bk:function bk(){},
bl:function bl(){},
dG(a,b){var s=b.c
return s==null?b.c=B.br(a,"e5",[b.x]):s},
eg(a){var s=a.w
if(s===6||s===7)return B.eg(a.x)
return s===11||s===12},
fG(a){return a.as},
dX(a,b){var s,r=b.length
for(s=0;s<r;++s)if(!a[s].b(b[s]))return!1
return!0},
aa(a){return B.d4(v.typeUniverse,a,!1)},
aw(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=B.aw(a1,s,a3,a4)
if(r===s)return a2
return B.er(a1,r,!0)
case 7:s=a2.x
r=B.aw(a1,s,a3,a4)
if(r===s)return a2
return B.eq(a1,r,!0)
case 8:q=a2.y
p=B.aN(a1,q,a3,a4)
if(p===q)return a2
return B.br(a1,a2.x,p)
case 9:o=a2.x
n=B.aw(a1,o,a3,a4)
m=a2.y
l=B.aN(a1,m,a3,a4)
if(n===o&&l===m)return a2
return B.dI(a1,n,l)
case 10:k=a2.x
j=a2.y
i=B.aN(a1,j,a3,a4)
if(i===j)return a2
return B.es(a1,k,i)
case 11:h=a2.x
g=B.aw(a1,h,a3,a4)
f=a2.y
e=B.hH(a1,f,a3,a4)
if(g===h&&e===f)return a2
return B.ep(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=B.aN(a1,d,a3,a4)
o=a2.x
n=B.aw(a1,o,a3,a4)
if(c===d&&n===o)return a2
return B.dJ(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw B.e(B.bz("Attempted to substitute unexpected RTI kind "+a0))}},
aN(a,b,c,d){var s,r,q,p,o=b.length,n=B.d5(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=B.aw(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
hI(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=B.d5(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=B.aw(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
hH(a,b,c,d){var s,r=b.a,q=B.aN(a,r,c,d),p=b.b,o=B.aN(a,p,c,d),n=b.c,m=B.hI(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new B.c4()
s.a=q
s.b=o
s.c=m
return s},
c(a,b){a[v.arrayRti]=b
return a},
eN(a){var s=a.$S
if(s!=null){if(typeof s=="number")return B.i1(s)
return a.$S()}return null},
i6(a,b){var s
if(B.eg(b))if(a instanceof B.ac){s=B.eN(a)
if(s!=null)return s}return B.aP(a)},
aP(a){if(a instanceof B.m)return B.X(a)
if(Array.isArray(a))return B.r(a)
return B.dM(J.ay(a))},
r(a){var s=a[v.arrayRti],r=t.b
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
X(a){var s=a.$ti
return s!=null?s:B.dM(a)},
dM(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return B.hm(a,s)},
hm(a,b){var s=a instanceof B.ac?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=B.h_(v.typeUniverse,s.name)
b.$ccache=r
return r},
i1(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=B.d4(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
i0(a){return B.ax(B.X(a))},
dP(a){var s
if(a instanceof B.N)return B.hW(a.$r,a.aF())
s=a instanceof B.ac?B.eN(a):null
if(s!=null)return s
if(t.R.b(a))return J.fi(a).a
if(Array.isArray(a))return B.r(a)
return B.aP(a)},
ax(a){var s=a.r
return s==null?a.r=new B.cb(a):s},
hW(a,b){var s,r,q=b,p=q.length
if(p===0)return t.cD
if(0>=p)return B.a(q,0)
s=B.bt(v.typeUniverse,B.dP(q[0]),"@<0>")
for(r=1;r<p;++r){if(!(r<q.length))return B.a(q,r)
s=B.eu(v.typeUniverse,s,B.dP(q[r]))}return B.bt(v.typeUniverse,s,a)},
f_(a){return B.ax(B.d4(v.typeUniverse,a,!1))},
hl(a){var s=this
s.b=B.hG(s)
return s.b(a)},
hG(a){var s,r,q,p,o
if(a===t.K)return B.hu
if(B.az(a))return B.hy
s=a.w
if(s===6)return B.hg
if(s===1)return B.eE
if(s===7)return B.hp
r=B.hF(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(B.az)){a.f="$i"+q
if(q==="j")return B.hs
if(a===t.m)return B.hr
return B.hx}}else if(s===10){p=B.hU(a.x,a.y)
o=p==null?B.eE:p
return o==null?B.dL(o):o}return B.he},
hF(a){if(a.w===8){if(a===t.S)return B.dO
if(a===t.i||a===t.H)return B.ht
if(a===t.N)return B.hw
if(a===t.y)return B.dN}return null},
hk(a){var s=this,r=B.hd
if(B.az(s))r=B.h8
else if(s===t.K)r=B.dL
else if(B.aQ(s)){r=B.hf
if(s===t.a3)r=B.h5
else if(s===t.aD)r=B.ey
else if(s===t.u)r=B.h2
else if(s===t.ae)r=B.dK
else if(s===t.I)r=B.h4
else if(s===t.aQ)r=B.h7}else if(s===t.S)r=B.E
else if(s===t.N)r=B.w
else if(s===t.y)r=B.h1
else if(s===t.H)r=B.cc
else if(s===t.i)r=B.h3
else if(s===t.m)r=B.h6
s.a=r
return s.a(a)},
he(a){var s=this
if(a==null)return B.aQ(s)
return B.i9(v.typeUniverse,B.i6(a,s),s)},
hg(a){if(a==null)return!0
return this.x.b(a)},
hx(a){var s,r=this
if(a==null)return B.aQ(r)
s=r.f
if(a instanceof B.m)return!!a[s]
return!!J.ay(a)[s]},
hs(a){var s,r=this
if(a==null)return B.aQ(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof B.m)return!!a[s]
return!!J.ay(a)[s]},
hr(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof B.m)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
eD(a){if(typeof a=="object"){if(a instanceof B.m)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
hd(a){var s=this
if(a==null){if(B.aQ(s))return a}else if(s.b(a))return a
throw B.B(B.eA(a,s),new Error())},
hf(a){var s=this
if(a==null||s.b(a))return a
throw B.B(B.eA(a,s),new Error())},
eA(a,b){return new B.bp("TypeError: "+B.el(a,B.O(b,null)))},
el(a,b){return B.bF(a)+": type '"+B.O(B.dP(a),null)+"' is not a subtype of type '"+b+"'"},
S(a,b){return new B.bp("TypeError: "+B.el(a,b))},
hp(a){var s=this
return s.x.b(a)||B.dG(v.typeUniverse,s).b(a)},
hu(a){return a!=null},
dL(a){if(a!=null)return a
throw B.B(B.S(a,"Object"),new Error())},
hy(a){return!0},
h8(a){return a},
eE(a){return!1},
dN(a){return!0===a||!1===a},
h1(a){if(!0===a)return!0
if(!1===a)return!1
throw B.B(B.S(a,"bool"),new Error())},
h2(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw B.B(B.S(a,"bool?"),new Error())},
h3(a){if(typeof a=="number")return a
throw B.B(B.S(a,"double"),new Error())},
h4(a){if(typeof a=="number")return a
if(a==null)return a
throw B.B(B.S(a,"double?"),new Error())},
dO(a){return typeof a=="number"&&Math.floor(a)===a},
E(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw B.B(B.S(a,"int"),new Error())},
h5(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw B.B(B.S(a,"int?"),new Error())},
ht(a){return typeof a=="number"},
cc(a){if(typeof a=="number")return a
throw B.B(B.S(a,"num"),new Error())},
dK(a){if(typeof a=="number")return a
if(a==null)return a
throw B.B(B.S(a,"num?"),new Error())},
hw(a){return typeof a=="string"},
w(a){if(typeof a=="string")return a
throw B.B(B.S(a,"String"),new Error())},
ey(a){if(typeof a=="string")return a
if(a==null)return a
throw B.B(B.S(a,"String?"),new Error())},
h6(a){if(B.eD(a))return a
throw B.B(B.S(a,"JSObject"),new Error())},
h7(a){if(a==null)return a
if(B.eD(a))return a
throw B.B(B.S(a,"JSObject?"),new Error())},
eH(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+B.O(a[q],b)
return s},
hE(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+B.eH(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=B.O(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
eB(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=B.c([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)A.b.m(a4,"T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return B.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+B.O(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=B.O(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+B.O(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+B.O(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=B.O(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
O(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=B.O(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+B.O(a.x,b)+">"
if(l===8){p=B.hJ(a.x)
o=a.y
return o.length>0?p+("<"+B.eH(o,b)+">"):p}if(l===10)return B.hE(a,b)
if(l===11)return B.eB(a,b,null)
if(l===12)return B.eB(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return B.a(b,n)
return b[n]}return"?"},
hJ(a){var s=B.f0(a)
if(s!=null)return s
return"minified:"+a},
h0(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
h_(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return B.d4(a,b,!1)
else if(typeof m=="number"){s=m
r=B.bs(a,5,"#")
q=B.d5(s)
for(p=0;p<s;++p)q[p]=r
o=B.br(a,b,q)
n[b]=o
return o}else return m},
fZ(a,b){return B.ev(a.tR,b)},
fY(a,b){return B.ev(a.eT,b)},
d4(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=B.et(a,null,b,!1)
r.set(b,s)
return s},
bt(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=B.et(a,b,c,!0)
q.set(c,r)
return r},
eu(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=B.dI(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
et(a,b,c,d){return B.fQ(B.fK(a,b,c,d))},
aj(a,b){b.a=B.hk
b.b=B.hl
return b},
bs(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new B.U(null,null)
s.w=b
s.as=c
r=B.aj(a,s)
a.eC.set(c,r)
return r},
er(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=B.fW(a,b,r,c)
a.eC.set(r,s)
return s},
fW(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!B.az(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&B.aQ(b.x)
if(r)return b
else if(s===1)return t.P}q=new B.U(null,null)
q.w=6
q.x=b
q.as=c
return B.aj(a,q)},
eq(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=B.fU(a,b,r,c)
a.eC.set(r,s)
return s},
fU(a,b,c,d){var s,r
if(d){s=b.w
if(B.az(b)||b===t.K)return b
else if(s===1)return B.br(a,"e5",[b])
else if(b===t.P||b===t.T)return t.bc}r=new B.U(null,null)
r.w=7
r.x=b
r.as=c
return B.aj(a,r)},
fX(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new B.U(null,null)
s.w=13
s.x=b
s.as=q
r=B.aj(a,s)
a.eC.set(q,r)
return r},
bq(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
fT(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
br(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+B.bq(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new B.U(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=B.aj(a,r)
a.eC.set(p,q)
return q},
dI(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+B.bq(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new B.U(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=B.aj(a,o)
a.eC.set(q,n)
return n},
es(a,b,c){var s,r,q="+"+(b+"("+B.bq(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new B.U(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=B.aj(a,s)
a.eC.set(q,r)
return r},
ep(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+B.bq(m)
if(j>0){s=l>0?",":""
g+=s+"["+B.bq(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+B.fT(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new B.U(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=B.aj(a,p)
a.eC.set(r,o)
return o},
dJ(a,b,c,d){var s,r=b.as+("<"+B.bq(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=B.fV(a,b,c,r,d)
a.eC.set(r,s)
return s},
fV(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=B.d5(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=B.aw(a,b,r,0)
m=B.aN(a,c,r,0)
return B.dJ(a,n,m,c!==m)}}l=new B.U(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return B.aj(a,l)},
fK(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
fQ(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=B.fM(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=B.en(a,r,l,k,!1)
else if(q===46)r=B.en(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(B.ar(a.u,a.e,k.pop()))
break
case 94:k.push(B.fX(a.u,k.pop()))
break
case 35:k.push(B.bs(a.u,5,"#"))
break
case 64:k.push(B.bs(a.u,2,"@"))
break
case 126:k.push(B.bs(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:B.fO(a,k)
break
case 38:B.fN(a,k)
break
case 63:p=a.u
k.push(B.er(p,B.ar(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(B.eq(p,B.ar(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:B.fL(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
B.eo(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
B.fR(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return B.ar(a.u,a.e,m)},
fM(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
en(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=B.h0(s,o.x)[p]
if(n==null)B.ce('No "'+p+'" in "'+B.fG(o)+'"')
d.push(B.bt(s,o,n))}else d.push(p)
return m},
fO(a,b){var s,r=a.u,q=B.em(a,b),p=b.pop()
if(typeof p=="string")b.push(B.br(r,p,q))
else{s=B.ar(r,a.e,p)
switch(s.w){case 11:b.push(B.dJ(r,s,q,a.n))
break
default:b.push(B.dI(r,s,q))
break}}},
fL(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=B.em(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=B.ar(p,a.e,o)
q=new B.c4()
q.a=s
q.b=n
q.c=m
b.push(B.ep(p,r,q))
return
case-4:b.push(B.es(p,b.pop(),s))
return
default:throw B.e(B.bz("Unexpected state under `()`: "+B.l(o)))}},
fN(a,b){var s=b.pop()
if(0===s){b.push(B.bs(a.u,1,"0&"))
return}if(1===s){b.push(B.bs(a.u,4,"1&"))
return}throw B.e(B.bz("Unexpected extended operation "+B.l(s)))},
em(a,b){var s=b.splice(a.p)
B.eo(a.u,a.e,s)
a.p=b.pop()
return s},
ar(a,b,c){if(typeof c=="string")return B.br(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return B.fP(a,b,c)}else return c},
eo(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=B.ar(a,b,c[s])},
fR(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=B.ar(a,b,c[s])},
fP(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw B.e(B.bz("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw B.e(B.bz("Bad index "+c+" for "+b.l(0)))},
i9(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=B.y(a,b,null,c,null)
r.set(c,s)}return s},
y(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(B.az(d))return!0
s=b.w
if(s===4)return!0
if(B.az(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(B.y(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return B.y(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return B.y(a,b.x,c,d,e)
return s!==6}if(s===7){if(!B.y(a,b.x,c,d,e))return!1
return B.y(a,B.dG(a,b),c,d,e)}if(s===6)return B.y(a,p,c,d,e)&&B.y(a,b.x,c,d,e)
if(q===7){if(B.y(a,b,c,d.x,e))return!0
return B.y(a,b,c,B.dG(a,d),e)}if(q===6)return B.y(a,b,c,p,e)||B.y(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.cY)return!0
if(q===12){if(b===t.g)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!B.y(a,j,c,i,e)||!B.y(a,i,e,j,c))return!1}return B.eC(a,b.x,c,d.x,e)}if(q===11){if(b===t.g)return!0
if(p)return!1
return B.eC(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return B.hq(a,b,c,d,e)}if(o&&q===10)return B.hv(a,b,c,d,e)
return!1},
eC(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!B.y(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!B.y(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!B.y(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!B.y(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!B.y(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
hq(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=B.bt(a,b,r[o])
return B.ex(a,p,null,c,d.y,e)}return B.ex(a,b.y,null,c,d.y,e)},
ex(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!B.y(a,b[s],d,e[s],f))return!1
return!0},
hv(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!B.y(a,r[s],c,q[s],e))return!1
return!0},
aQ(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!B.az(a))if(s!==6)r=s===7&&B.aQ(a.x)
return r},
az(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
ev(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
d5(a){return a>0?new Array(a):v.typeUniverse.sEA},
U:function U(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
c4:function c4(){this.c=this.b=this.a=null},
cb:function cb(a){this.a=a},
c3:function c3(){},
bp:function bp(a){this.a=a},
dC(a,b,c){return b.i("@<0>").ae(c).i("dB<1,2>").a(B.eR(a,new B.a5(b.i("@<0>").ae(c).i("a5<1,2>"))))},
cI(a,b){return new B.a5(a.i("@<0>").ae(b).i("a5<1,2>"))},
fz(a){return new B.bi(a.i("bi<0>"))},
dD(a){var s,r
if(B.dU(a))return"{...}"
s=new B.aM("")
try{r={}
A.b.m($.P,a)
s.a+="{"
r.a=!0
a.U(0,new B.cK(r,s))
s.a+="}"}finally{if(0>=$.P.length)return B.a($.P,-1)
$.P.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
bi:function bi(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
bj:function bj(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
a6:function a6(){},
F:function F(){},
cK:function cK(a,b){this.a=a
this.b=b},
aL:function aL(){},
bo:function bo(){},
hC(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=B.f2(r)
q=B.dx(String(s),null)
throw B.e(q)}q=B.dd(p)
return q},
dd(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new B.c6(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=B.dd(a[s])
return a},
ea(a,b,c){return new B.b2(a,b)},
hb(a){return a.bN()},
fI(a,b){return new B.d0(a,[],B.hT())},
fJ(a,b,c){var s,r=new B.aM(""),q=B.fI(r,b)
q.av(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
c6:function c6(a,b){this.a=a
this.b=b
this.c=null},
c7:function c7(a){this.a=a},
bC:function bC(){},
bE:function bE(){},
b2:function b2(a,b){this.a=a
this.b=b},
bN:function bN(a,b){this.a=a
this.b=b},
cC:function cC(){},
cE:function cE(a){this.b=a},
cD:function cD(a){this.a=a},
d1:function d1(){},
d2:function d2(a,b){this.a=a
this.b=b},
d0:function d0(a,b,c){this.c=a
this.a=b
this.b=c},
i7(a){var s=B.fC(a,null)
if(s!=null)return s
throw B.e(B.dx(a,null))},
cJ(a,b,c,d){var s,r=c?J.fu(a,d):J.ft(a,d)
if(a!==0&&b!=null)for(s=0;s<r.length;++s)r[s]=b
return r},
fA(a,b,c){var s,r,q=B.c([],c.i("f<0>"))
for(s=a.length,r=0;r<a.length;a.length===s||(0,B.aR)(a),++r)A.b.m(q,c.a(a[r]))
q.$flags=1
return q},
L(a,b){var s,r
if(Array.isArray(a))return B.c(a.slice(0),b.i("f<0>"))
s=B.c([],b.i("f<0>"))
for(r=J.bw(a);r.u();)A.b.m(s,r.gv())
return s},
dF(a){return new B.aY(a,B.e9(a,!1,!0,!1,!1,""))},
eh(a,b,c){var s=J.bw(b)
if(!s.u())return a
if(c.length===0){do a+=B.l(s.gv())
while(s.u())}else{a+=B.l(s.gv())
while(s.u())a=a+c+B.l(s.gv())}return a},
e4(a,b,c){var s,r,q
for(s=a.length,r=0;r<s;++r){q=a[r]
if(q.b===b)return q}throw B.e(B.fj(b,"name","No enum value with that name"))},
bF(a){if(typeof a=="number"||B.dN(a)||a==null)return J.bx(a)
if(typeof a=="string")return JSON.stringify(a)
return B.ee(a)},
bz(a){return new B.by(a)},
dw(a,b){return new B.a2(!1,null,b,a)},
fj(a,b,c){return new B.a2(!0,a,b,c)},
ef(a){var s=null
return new B.aJ(s,s,!1,s,s,a)},
cN(a,b){return new B.aJ(null,null,!0,a,b,"Value not in range")},
aK(a,b,c,d,e){return new B.aJ(b,c,!0,a,d,"Invalid value")},
fE(a,b,c){if(0>a||a>c)throw B.e(B.aK(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw B.e(B.aK(b,a,c,"end",null))
return b}return c},
fD(a,b){if(a<0)throw B.e(B.aK(a,0,null,b,null))
return a},
e6(a,b,c,d,e){return new B.bG(b,!0,a,e,"Index out of range")},
cU(a){return new B.bf(a)},
ej(a){return new B.c_(a)},
a4(a){return new B.bD(a)},
dx(a,b){return new B.cA(a,b)},
fs(a,b,c){var s,r
if(B.dU(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=B.c([],t.s)
A.b.m($.P,a)
try{B.hz(a,s)}finally{if(0>=$.P.length)return B.a($.P,-1)
$.P.pop()}r=B.eh(b,t.e.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
dy(a,b,c){var s,r
if(B.dU(a))return b+"..."+c
s=new B.aM(b)
A.b.m($.P,a)
try{r=s
r.a=B.eh(r.a,a,", ")}finally{if(0>=$.P.length)return B.a($.P,-1)
$.P.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
hz(a,b){var s,r,q,p,o,n,m,l=a.gD(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.u())return
s=B.l(l.gv())
A.b.m(b,s)
k+=s.length+2;++j}if(!l.u()){if(j<=5)return
if(0>=b.length)return B.a(b,-1)
r=b.pop()
if(0>=b.length)return B.a(b,-1)
q=b.pop()}else{p=l.gv();++j
if(!l.u()){if(j<=4){A.b.m(b,B.l(p))
return}r=B.l(p)
if(0>=b.length)return B.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gv();++j
for(;l.u();p=o,o=n){n=l.gv();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return B.a(b,-1)
k-=b.pop().length+2;--j}A.b.m(b,"...")
return}}q=B.l(p)
r=B.l(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return B.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)A.b.m(b,m)
A.b.m(b,q)
A.b.m(b,r)},
ec(a,b,c,d){var s
if(A.E===c){s=A.f.gB(a)
b=J.a1(b)
return B.cR(B.a8(B.a8($.cf(),s),b))}if(A.E===d){s=A.f.gB(a)
b=J.a1(b)
c=J.a1(c)
return B.cR(B.a8(B.a8(B.a8($.cf(),s),b),c))}s=A.f.gB(a)
b=J.a1(b)
c=J.a1(c)
d=J.a1(d)
d=B.cR(B.a8(B.a8(B.a8(B.a8($.cf(),s),b),c),d))
return d},
fB(a){var s,r,q=$.cf()
for(s=a.length,r=0;r<a.length;a.length===s||(0,B.aR)(a),++r)q=B.a8(q,J.a1(a[r]))
return B.cR(q)},
c2:function c2(){},
n:function n(){},
by:function by(a){this.a=a},
be:function be(){},
a2:function a2(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aJ:function aJ(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bG:function bG(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bf:function bf(a){this.a=a},
c_:function c_(a){this.a=a},
bW:function bW(a){this.a=a},
bD:function bD(a){this.a=a},
bQ:function bQ(){},
bc:function bc(){},
cZ:function cZ(a){this.a=a},
cA:function cA(a,b){this.a=a
this.b=b},
p:function p(){},
aH:function aH(a,b,c){this.a=a
this.b=b
this.$ti=c},
b8:function b8(){},
m:function m(){},
aM:function aM(a){this.a=a},
c5:function c5(){},
as:function as(){this.b=this.a=0},
ib(){var s,r=new B.dq()
if(typeof r=="function")B.ce(B.dw("Attempting to rewrap a JS function.",null))
s=function(a,b){return function(c){return a(b,c,arguments.length)}}(B.h9,r)
s[$.dZ()]=r
v.G.beStarPelea=s},
dq:function dq(){},
Y:function Y(a,b){this.a=a
this.b=b},
hV(a,b,c){var s,r=A.c.k(b,0,1)
switch(a.a){case 0:s=new B.aE(A.c.R(1+2*r),0.975,1,0)
break
case 1:s=new B.aE(0,1.04+0.04*r,1,0.5)
break
case 2:s=new B.aE(0,0.99,0.975-0.025*r,0)
break
case 3:s=new B.aE(0,1+(0.01+0.03*r)*A.c.k(c/100,0.4,1),1,0)
break
default:s=null}return s},
K:function K(a,b){this.a=a
this.b=b},
aE:function aE(a,b,c,d){var _=this
_.a=a
_.c=b
_.d=c
_.e=d},
R:function R(a,b){this.a=a
this.b=b},
o:function o(a,b){this.a=a
this.b=b},
ch:function ch(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,a0){var _=this
_.a=a
_.b=$
_.e=_.d=_.c=null
_.r=!1
_.x=_.w=1
_.z=!1
_.as=null
_.ax=_.at=""
_.k2=_.k1=_.id=_.go=_.fy=_.fx=_.fr=_.dy=_.dx=_.db=_.cy=_.cx=_.CW=_.ch=_.ay=0
_.k3=b
_.k4=c
_.ok=d
_.p1=e
_.p2=f
_.p3=g
_.p4=0
_.xr=_.x2=_.x1=_.to=_.ry=_.rx=!1
_.bA=_.bz=_.by=_.bx=_.bw=_.bv=_.aQ=_.aP=_.E=_.P=_.y2=_.y1=0
_.an=h
_.a9=i
_.bC=_.bB=_.aX=_.aW=_.aV=_.aU=_.aT=_.aS=_.Z=_.aR=0
_.aY=$
_.bD=j
_.aZ=k
_.cO=_.cN=_.cM=_.ap=_.ao=0
_.cP=l
_.aa=m
_.ab=n
_.cQ=o
_.cR=p
_.cT=_.cS=0
_.t=q
_.cV=_.cU=null
_.q=!0
_.b0=_.b_=_.bF=_.bE=_.ac=_.J=0
_.ar=_.aq=1
_.bG=!1
_.aM=$
_.dd=_.dc=!1
_.cI=_.cH=0
_.am=null
_.bu=!1
_.K=null
_.a8=_.a7=1
_.aO=_.aN=0
_.cJ=r
_.cK=s
_.cL=a0},
cx:function cx(a){this.a=a},
cy:function cy(a){this.a=a},
cj:function cj(a){this.a=a},
ci:function ci(){},
cn:function cn(){},
co:function co(){},
cp:function cp(){},
cq:function cq(a,b,c){this.a=a
this.b=b
this.c=c},
cr:function cr(a,b,c){this.a=a
this.b=b
this.c=c},
cw:function cw(a,b,c){this.a=a
this.b=b
this.c=c},
ck:function ck(a,b,c){this.a=a
this.b=b
this.c=c},
cl:function cl(a,b,c){this.a=a
this.b=b
this.c=c},
cm:function cm(a,b,c){this.a=a
this.b=b
this.c=c},
ct:function ct(a,b,c){this.a=a
this.b=b
this.c=c},
cu:function cu(a,b,c){this.a=a
this.b=b
this.c=c},
cs:function cs(a,b,c){this.a=a
this.b=b
this.c=c},
cv:function cv(a,b,c){this.a=a
this.b=b
this.c=c},
cz:function cz(a){this.a=a},
Z:function Z(a,b){this.a=a
this.b=b},
a0:function a0(a,b){this.a=a
this.b=b},
am:function am(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
_.b=a
_.d=b
_.e=c
_.cx=d
_.db=100
_.fx=e
_.k4=-1
_.ok=f
_.p1=g
_.p2=h
_.p3=i
_.p4=j
_.R8=k
_.RG=l
_.rx=m
_.ry=n
_.to=o
_.y2=_.y1=_.xr=_.x2=100
_.P=p
_.E=q
_.a9=r
_.Z=s},
hO(a){return null},
eK(a){var s=a.toUpperCase()
if(A.d.j(s,"H\xcdGADO")||A.d.j(s,"HIGADO")||A.d.j(s,"CUERPO"))return A.D
if(A.d.j(s,"PATADA")||A.d.j(s,"KICK"))return A.w
if(A.d.j(s,"RODILL"))return A.r
if(A.d.j(s,"CODO"))return A.x
if(A.d.j(s,"UPPERCUT"))return A.C
if(A.d.j(s,"GANCHO")||A.d.j(s,"HOOK"))return A.B
return A.q},
eL(a){var s=a.toLowerCase()
if(A.d.j(s,"mata"))return A.ad
if(A.d.j(s,"triangulo")||A.d.j(s,"tri\xe1ngulo"))return A.ab
if(A.d.j(s,"armbar"))return A.Q
if(A.d.j(s,"guillotina"))return A.aY
return A.ac},
dR(a){var s=B.hO(null)
if(s!=null)return s
return B.hX(a)},
hX(a){return null},
q:function q(a,b){this.a=a
this.b=b},
hM(a){var s,r=A.d.d6(a),q=B.dF("[\"\u201c\u201d\xab\xbb']")
r=B.v(r.toLowerCase(),q,"")
q=B.dF("\\s+")
s=B.v(r,q," ")
A:{if("the great"===s){r=A.aU
break A}if("el matador"===s||"matador"===s){r=A.aV
break A}if("the notorious"===s||"notorious"===s){r=A.aW
break A}if("rocky"===s){r=A.aX
break A}if("the iceman"===s||"iceman"===s){r=A.aa
break A}r=null
break A}return r},
ab:function ab(a,b){this.a=a
this.b=b},
cF:function cF(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i},
bU:function bU(a,b,c,d){var _=this
_.b=a
_.c=b
_.d=c
_.e=d},
C:function C(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h},
G:function G(a,b,c,d,e){var _=this
_.c=a
_.d=b
_.e=c
_.a=d
_.b=e},
aC:function aC(a,b){this.a=a
this.b=b},
ad:function ad(a,b){this.b=a
this.d=b},
cX:function cX(a,b,c){this.a=a
this.b=b
this.c=c},
eX(a){var s
switch(a.a){case 0:s="se rompe la mano"
break
case 1:s="se lesiona el pie"
break
case 2:s="se lesiona la rodilla"
break
case 3:s="se fisura una costilla"
break
case 4:s="se lesiona el hombro"
break
default:s=null}return s},
eU(a){var s
switch(a.a){case 0:s=0.82
break
case 1:s=0.9
break
case 4:s=0.92
break
default:s=1
break}return s},
eZ(a){var s=0.94
switch(a.a){case 2:s=0.9
break
case 1:break
case 3:s=0.95
break
case 4:break
case 0:s=0.97
break
default:s=null}return s},
hL(a){var s
switch(a.a){case 3:s=2.5
break
case 2:s=1.5
break
default:s=0.5
break}return s},
ip(a,b,c){var s=a.A()
if(b){if(s<0.55)return A.aJ
if(s<0.8)return A.mw
if(s<0.92)return A.a0
return A.N}if(c){if(s<0.4)return A.mx
if(s<0.75)return A.N
return A.a0}if(s<0.45)return A.N
if(s<0.75)return A.a0
return A.aJ},
ah:function ah(a,b){this.a=a
this.b=b},
cG:function cG(a,b,c){this.a=a
this.b=b
this.c=c},
hh(a,b,c,d){var s,r
if(b!==A.i&&b!==A.h)return A.a2
s=d.h(10)
if(b===A.h){if(a!==A.A)return A.a5
return s<5?A.a3:A.P}switch(c.a){case 2:r=4
break
case 1:r=1
break
default:r=2
break}switch(a.a){case 2:r=A.a4
break
case 1:if(s<r+2)r=A.aR
else r=s<8?A.O:A.H
break
case 0:if(s<r-1)r=A.a7
else if(s<5)r=A.aP
else if(s<7)r=A.H
else r=s<9?A.O:A.P
break
default:r=null}return r},
hi(a,b){var s
A:{if(A.q===a){s=A.H
break A}if(A.B===a||A.D===a){s=A.O
break A}if(A.C===a){s=A.P
break A}if(A.w===a){s=A.a7
break A}if(A.I===a){s=A.a4
break A}if(A.r===a){s=A.a5
break A}if(A.x===a){s=A.a3
break A}s=b!==A.i&&b!==A.h?A.a2:A.H
break A}return s},
hj(a,b,c,d,e,f){var s,r,q,p,o,n,m,l,k,j=a.a,i=j[6]
if(!(b<i.length))return B.a(i,b)
s=i[b]
i=j[5]
if(!(b<i.length))return B.a(i,b)
r=s+i[b]
if(r===0||e===0)return A.iQ
q=Math.min(r,e)
p=s===0?0:Math.max(1,A.c.R(s*q/r))
i=B.c([],t.U)
for(o=t.aV,n=0;n<3;++n){m=A.hS[n]
l=j[12]
if(!(b<l.length))return B.a(l,b)
A.b.ak(i,B.cJ(J.bv(l[b],m.a),m,!1,o))}A.b.az(i,f)
j=B.c([],t.Y)
for(k=0;k<q;++k)j.push(new B.de(k,p,i,b,c,d,f).$0())
return j},
hD(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.c([],t.Y),e=new B.dg(),d=t.t,c=A.b.au(B.c([0,1],d),0,new B.df(a),t.S)
d=B.c([],d)
for(s=a.a,r=c<=16,q=0;q<2;++q){if(r){p=s[6]
if(!(q<p.length))return B.a(p,q)
p=p[q]
o=s[5]
if(!(q<o.length))return B.a(o,q)
o=p+o[q]
p=o}else{p=s[6]
if(!(q<p.length))return B.a(p,q)
p=p[q]
o=s[5]
if(!(q<o.length))return B.a(o,q)
o=A.c.R((p+o[q])*16/c)
p=o}d.push(p)}n=s[10]
r=s[3]
p=r.length
if(0>=p)return B.a(r,0)
o=r[0]
if(1>=p)return B.a(r,1)
m=o+r[1]>0
r=b!==A.i&&b!==A.h
p=n!==A.i
l=r!==(p&&n!==A.h)||b===A.h!==(n===A.h)||m
k=new B.dh(a,a0,l,d,a1)
A.b.ak(f,k.$2(b,1))
for(q=0;q<2;++q){d=s[7]
if(!(q<d.length))return B.a(d,q)
d=d[q]
r=s[3]
if(!(q<r.length))return B.a(r,q)
j=Math.min(2,Math.max(0,d-r[q]))
for(i=0;i<j;++i)A.b.m(f,e.$4$acierta(q,A.a8,b,!1))}for(h=b,q=0;q<2;++q){d=s[3]
if(!(q<d.length))return B.a(d,q)
if(d[q]>0){if(h!==A.i&&h!==A.h)A.b.m(f,e.$3(1-q,A.a9,A.i))
A.b.m(f,e.$3(q,A.aM,A.t))
h=A.t}}g=s[8]?0:1
for(q=0;q<2;++q){i=0
for(;;){d=s[2]
if(!(q<d.length))return B.a(d,q)
if(!(i<Math.min(2,d[q])))break
A.b.m(f,e.$3(q,A.aN,h));++i}}if(h!==n){d=h!==A.i
if(d&&h!==A.h)r=!(p&&n!==A.h)
else r=!1
if(r){A.b.m(f,e.$3(g,A.a9,A.i))
if(n===A.h)A.b.m(f,e.$3(g,A.a6,n))}else if(!(d&&h!==A.h)&&p&&n!==A.h)A.b.m(f,e.$3(g,A.aT,n))
else if(d&&h!==A.h)A.b.m(f,e.$3(g,A.aS,n))
else A.b.m(f,e.$3(g,n===A.h?A.a6:A.aQ,n))
h=n}for(q=0;q<2;++q){i=0
for(;;){d=s[11]
if(!(q<d.length))return B.a(d,q)
if(!(i<Math.min(2,d[q])))break
A.b.m(f,e.$3(q,A.a1,h));++i}}if(l)A.b.ak(f,k.$2(h,0))
return f},
ew(a,b){var s,r,q,p,o,n=new B.d8(a),m=new B.da(),l=a.$flags|0
for(;;){s=n.$0()
if(typeof s!=="number")return s.bR()
if(!(s>b&&a.length!==0))break
r=A.b.b6(a,new B.d6(m))
q=r>=0?r:A.b.b6(a,m)
p=q>=0?q:A.b.b6(a,new B.d7())
s=p>=0?p:0
l&1&&B.aS(a,"removeAt",1)
o=a.length
if(s>=o)B.ce(B.cN(s,null))
a.splice(s,1)[0]}},
i2(c3,c4,c5,c6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1=B.c([c4.b,c5.b],t.E),c2=B.c([],t.k)
for(s=c3.a,r=t.S,q=t.t,p=c3.b,o=c6*31,n=c3.d,m=n!=="KO",l=c3.c,k=l==="b",l=l==="a",j=c3.f,i=j>0,h=j*200,g=n==="TKO",j=c3.r,f=j===A.I,e=j===A.D,d=A.i,c=0,b=0,a=0;a<s.length;++a){a0=s[a]
a1=a0.a
a2=a1[1]
if(a2!==c){c=a2
d=A.i
b=0}a3=new B.as()
a3.ad(A.f.b7(o+a,2147483647))
a4=B.hD(a0,d,c1,a3)
d=a1[10]
a5=p&&a===s.length-1&&!A.d.b9(n,"DEC")
a6=a1[9]
a7=Math.max(b,(a6-1)*12e3)
a8=a6*12e3
if(a5){a9=i?h:a8
a9=Math.max(a9,a7)
if(l)b0=0
else b0=k?1:null
b1=!m||g
b2=A.d.b9(n,"SUB")
if(b0!=null)a6=b1||b2
else a6=!1
if(a6){b3=b2?A.a1:B.hi(j,d)
a9=Math.max(a9,a7+b3.c+60)}else b3=null
a6=b3==null
a8=a9-(a6?0:b3.c+60)
B.ew(a4,a8-a7)
if(!a6){b0.toString
if(e)a6=A.aK
else a6=f?A.aL:A.A
A.b.m(a4,new B.av([b3,!0,a1[10],b0,a6]))
a8=a9}}else{B.ew(a4,a8-a7)
a9=null}b4=Math.max(0,a8-a7-A.b.au(a4,0,new B.dk(),r))
a6=B.c([],q)
for(b5=0;b5<a4.length;++b5)a6.push(A.c.cW(b4*(b5+a3.A())/a4.length))
for(b6=a7,b5=0;b5<a4.length;++b5){b7=a4[b5]
if(!(b5<a6.length))return B.a(a6,b5)
b8=b6+a6[b5]
b9=b7.a
A.b.m(c2,new B.bd(c,b8,b9[3],b9[0],b9[4],b9[1],b9[2]))
b9=b9[0].c
b6+=b9+60
b=b8+b9+60}if(a5){c0=k?1:0
a9.toString
A.b.m(c2,new B.bd(c,Math.max(a9,b),c0,A.aO,A.A,!0,a1[10]))}}return c2},
h:function h(a,b,c){this.c=a
this.a=b
this.b=c},
x:function x(a,b){this.a=a
this.b=b},
bd:function bd(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
de:function de(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
dg:function dg(){},
df:function df(a){this.a=a},
dh:function dh(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
d8:function d8(a){this.a=a},
d9:function d9(){},
da:function da(){},
d6:function d6(a){this.a=a},
d7:function d7(){},
dk:function dk(){},
dc(a){var s=a.x2,r=a.xr,q=a.y1
return new B.bn([a.y2,s,r,q])},
ez(a){var s=t.t,r=B.c([a.cx,a.cy],s),q=B.c([a.bk(a.cx,a.am,a.e,a.aq)-a.cx,a.bk(a.cy,a.e,a.am,a.ar)-a.cy],s),p=t.S,o=B.L(a.k3,p)
p=B.L(a.k4,p)
return B.c([r,q,o,p,B.c([a.k1,a.k2],s),B.c([a.db,a.dx],s),B.c([a.go,a.id],s),B.c([a.dy,a.fr],s)],t.p)},
eG(a){var s,r,q,p,o,n,m,l,k,j,i,h=B.c([],t.t)
for(s=a.c,r=a.b,q=r.c,p=0;p<s.length;++p){o=s[p]
if(!(p<8))return B.a(q,p)
h.push(A.f.k(o+q[p],1,99))}s=h.length
if(0>=s)return B.a(h,0)
q=h[0]
if(1>=s)return B.a(h,1)
o=h[1]
if(2>=s)return B.a(h,2)
n=h[2]
if(3>=s)return B.a(h,3)
m=h[3]
if(4>=s)return B.a(h,4)
l=h[4]
if(5>=s)return B.a(h,5)
k=h[5]
if(6>=s)return B.a(h,6)
j=h[6]
if(7>=s)return B.a(h,7)
h=h[7]
s=t.N
i=t.S
i=new B.am(a.a,28,"Welterweight",B.c([],t.l),B.cI(s,i),q,o,n,m,l,k,j,70,65,h,B.cI(s,i),B.fz(t.o),B.c([],t.J),A.al)
h=r===A.ak?0:r.a
if(!(h<6))return B.a(A.au,h)
i.Z=A.au[h]
i.k4=40
return i},
id(b3,b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=new B.as()
b2.ad(b8)
s=t.t
r=B.c([0,0,0],s)
q=B.c([0,0,0],s)
p=t.s
o=B.c([],p)
n=B.c([],p)
m=B.c([],p)
l=B.c([],p)
k=t.n
j=B.c([],k)
k=B.c([],k)
i=B.c([],t.cA)
h=B.c([],t.G)
p=B.c([],p)
g=B.c([0,0,0],s)
s=B.c([0,0,0],s)
f=t.p
e=B.c([],f)
d=B.c([],f)
c=B.Q("crowdCheer")
b=B.Q("crowdBoo")
a=B.Q("refWarning")
a0=new B.ch(b2,r,q,o,n,m,l,j,k,i,h,p,g,s,e,d,A.i,c,b,a)
a1=B.eG(b3)
a2=B.eG(b4)
a3=B.c([],t.w)
a4=B.cJ(2,new B.au(A.S,A.y),!1,t.b0)
a5=new B.ds(a0,a4)
b2=t.V
a6=0
for(;;){s=a0.z
r=!s
if(!(r&&a0.w<=b5))break
a7=a0.w
if(a7!==a6){A.b.F(a4,0,a5.$4(b6,0,a1,a2))
A.b.F(a4,1,a5.$4(b7,1,a2,a1))
a0.bt(a1,a4[0].a,0.6,!0)
a0.bt(a2,a4[1].a,0.6,!1)
a6=a7}a8=a0.w
a9=a0.x
b0=B.c([B.dc(a1),B.dc(a2)],b2)
b1=B.ez(a0)
s=a4[0].b
a1.db=s===A.y?97:100
r=a4[1].b
a2.db=r===A.y?97:100
a0.d4(a1,s,a2,r)
s=new B.dt(B.ez(a0),b1)
r=B.c([B.dc(a1),B.dc(a2)],b2)
q=s.$1(0)
p=s.$1(1)
o=B.c([s.$1(2),s.$1(3)],f)
n=s.$1(4)
m=s.$1(5)
l=s.$1(6)
s=s.$1(7)
k=a0.t
A.b.m(a3,new B.bm([b0,a8,s,m,r,p,q,n,a0.q,a9,k,l,o]))}if(r)b2=null
else{b2=a0.as
if(b2==null)b2="empate"
else b2=b2===a1?"a":"b"}return new B.cP(a3,s,b2,a0.at,Math.min(a0.w,3),a0.ay,a0.K)},
cg:function cg(a,b,c){this.a=a
this.b=b
this.c=c},
aG:function aG(a,b){this.a=a
this.b=b},
cP:function cP(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
ds:function ds(a,b){this.a=a
this.b=b},
dt:function dt(a,b){this.a=a
this.b=b},
T:function T(a,b,c){this.c=a
this.a=b
this.b=c},
cO:function cO(){},
ie(a,b,c){return B.ii(a,B.dF("\\{(\\d+)\\}"),t.A.a(t.bj.a(new B.du(b,c))),null)},
hY(a,b,c,d,e){var s,r,q
d=a.cB(b,d)
s=b.n(0,d)
if(s==null||s.length===0)return""
r=s.length
q=a.cY(d,r)
if(!(q>=0&&q<r))return B.a(s,q)
return B.ie(s[q],c.n(0,d+"#"+q),e)},
cV:function cV(a,b){this.a=a
this.b=b},
cW:function cW(a,b){this.a=a
this.b=b},
du:function du(a,b){this.a=a
this.b=b},
ek(a,b){var s=A.av.n(0,a.b+"|"+b)
return s==null?A.M:s},
cY:function cY(a,b){this.a=a
this.b=b},
f0(a){return v.mangledGlobalNames[a]},
il(a){throw B.B(B.eb(a),new Error())},
dY(){throw B.B(B.eb(""),new Error())},
h9(a,b,c){t.Z.a(a)
if(B.E(c)>=1)return a.$1(b)
return a.$0()},
eM(a,b){var s
if(b===1)s=0.08*a
else s=b===2?0.04*a:0
return s},
eP(a){var s=A.f.k(0,0,100)
return 1-s*0.0012},
Q(a){var s,r=A.m4.n(0,a)
if(r==null)return A.M
s=r.n(0,"es")
if(s==null)s=r.n(0,"es")
return s==null?A.M:s},
eQ(a){var s,r=B.w(a.n(0,"nombre")),q=B.e4(A.li,B.w(a.n(0,"estilo")),t.r),p=B.c([],t.t)
for(s=J.bw(t.j.a(a.n(0,"atributos")));s.u();)p.push(A.c.S(B.cc(s.gv())))
return new B.cg(r,q,p)},
eF(a){var s,r,q,p,o,n
if(a==null)return A.bz
s=B.c([],t.Q)
r=t.L.a(a.n(0,"elecciones"))
r=J.bw(r==null?A.iR:r)
q=t._
while(r.u()){p=r.gv()
if(p==null)o=null
else{o=J.bu(p)
n=A.b.cX(A.iT,B.w(o.n(p,"tactica")))
if(!(n>=0&&n<4))return B.a(A.as,n)
n=A.as[n]
n=new B.au(B.e4(A.f1,B.w(o.n(p,"consejo")),q),n)
o=n}s.push(o)}r=B.dK(a.n(0,"maquinaDesde"))
return new B.aG(s,r==null?null:A.c.S(r))},
db(a){var s=a.a
return B.c([s[1],s[2],s[3],s[0]],t.n)},
ig(a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a1.r
a0=a0==null?null:a0.b
s=B.c([],t.x)
for(r=a1.a,q=r.length,p=t.f,o=t.O,n=0;n<r.length;r.length===q||(0,B.aR)(r),++n){m=r[n].a
l=m[1]
k=m[9]
j=B.c([B.db(J.bv(m[0],0)),B.db(J.bv(m[0],1))],o)
i=B.c([B.db(J.bv(m[4],0)),B.db(J.bv(m[4],1))],o)
h=m[6]
g=m[5]
f=m[12]
e=m[7]
d=m[3]
c=m[11]
b=m[2]
a=m[10]
m=m[8]?1:0
s.push(B.c([l,k,j,i,h,g,f,e,d,c,b,a.a,m],p))}return B.dC(["terminada",a1.b,"ganador",a1.c,"metodo",a1.d,"asalto",a1.e,"segundoFinal",a1.f,"arma",a0,"fotogramas",s],t.N,t.z)},
hP(a){var s,r,q,p,o,n,m,l,k=t.c,j=B.eQ(k.a(a.n(0,"a"))),i=B.eQ(k.a(a.n(0,"b"))),h=A.c.S(B.cc(a.n(0,"semilla")))
k=t.h
s=B.eF(k.a(a.n(0,"ladoA")))
k=B.eF(k.a(a.n(0,"ladoB")))
r=B.id(j,i,A.c.S(B.cc(a.n(0,"hasta"))),s,k,h)
k=B.ig(r)
s=B.c([],t.p)
for(q=B.i2(r,j,i,h),p=q.length,o=t.t,n=0;n<q.length;q.length===p||(0,B.aR)(q),++n){m=q[n]
l=m.f?1:0
s.push(B.c([m.a,m.b,m.c,m.d.a,m.e.a,l,m.r.a],o))}return B.dC(["resultado",k,"guion",s],t.N,t.z)},
io(a){return a}},A={}
var w=[B,J,A]
var $={}
B.dz.prototype={}
J.bH.prototype={
a0(a,b){return a===b},
gB(a){return B.ba(a)},
l(a){return"Instance of '"+B.bS(a)+"'"},
gV(a){return B.ax(B.dM(this))}}
J.bJ.prototype={
l(a){return String(a)},
gB(a){return a?519018:218159},
gV(a){return B.ax(t.y)},
$iV:1,
$ik:1}
J.aX.prototype={
a0(a,b){return null==b},
l(a){return"null"},
gB(a){return 0},
$iV:1}
J.b_.prototype={$ia_:1}
J.ag.prototype={
gB(a){return 0},
l(a){return String(a)}}
J.bR.prototype={}
J.aq.prototype={}
J.af.prototype={
l(a){var s=a[$.f3()]
if(s==null)s=a[$.dZ()]
if(s==null)return this.bW(a)
return"JavaScript function for "+J.bx(s)},
$ian:1}
J.aZ.prototype={
gB(a){return 0},
l(a){return String(a)}}
J.b0.prototype={
gB(a){return 0},
l(a){return String(a)}}
J.f.prototype={
m(a,b){B.r(a).c.a(b)
a.$flags&1&&B.aS(a,29)
a.push(b)},
bO(a,b){var s=B.r(a)
return new B.W(a,s.i("k(1)").a(b),s.i("W<1>"))},
ak(a,b){B.r(a).i("p<1>").a(b)
a.$flags&1&&B.aS(a,"addAll",2)
this.bX(a,b)
return},
bX(a,b){var s,r
t.b.a(b)
s=b.length
if(s===0)return
if(a===b)throw B.e(B.a4(a))
for(r=0;r<s;++r)a.push(b[r])},
aK(a){a.$flags&1&&B.aS(a,"clear","clear")
a.length=0},
bK(a,b){var s,r=B.cJ(a.length,"",!1,t.N)
for(s=0;s<a.length;++s)this.F(r,s,B.l(a[s]))
return r.join(b)},
au(a,b,c,d){var s,r,q
d.a(b)
B.r(a).ae(d).i("1(1,2)").a(c)
s=a.length
for(r=b,q=0;q<s;++q){r=c.$2(r,a[q])
if(a.length!==s)throw B.e(B.a4(a))}return r},
Y(a,b){if(!(b<a.length))return B.a(a,b)
return a[b]},
ba(a,b,c){if(b<0||b>a.length)throw B.e(B.aK(b,0,a.length,"start",null))
if(c==null)c=a.length
else if(c<b||c>a.length)throw B.e(B.aK(c,b,a.length,"end",null))
if(b===c)return B.c([],B.r(a))
return B.c(a.slice(b,c),B.r(a))},
bU(a,b){return this.ba(a,b,null)},
gbI(a){if(a.length>0)return a[0]
throw B.e(B.e7())},
gbL(a){var s=a.length
if(s>0)return a[s-1]
throw B.e(B.e7())},
bT(a,b){var s,r,q,p,o,n=B.r(a)
n.i("b(1,1)?").a(b)
a.$flags&2&&B.aS(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.hn()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.bR()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(B.hR(b,2))
if(p>0)this.cr(a,p)},
cr(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
az(a,b){var s,r,q,p
a.$flags&2&&B.aS(a,"shuffle")
if(b==null)b=A.b6
s=a.length
while(s>1){r=b.h(s);--s
q=a.length
if(!(s<q))return B.a(a,s)
p=a[s]
if(!(r>=0&&r<q))return B.a(a,r)
a[s]=a[r]
a[r]=p}},
cX(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return B.a(a,s)
if(J.ak(a[s],b))return s}return-1},
j(a,b){var s
for(s=0;s<a.length;++s)if(J.ak(a[s],b))return!0
return!1},
gbJ(a){return a.length!==0},
l(a){return B.dy(a,"[","]")},
gD(a){return new J.al(a,a.length,B.r(a).i("al<1>"))},
gB(a){return B.ba(a)},
gp(a){return a.length},
n(a,b){B.E(b)
if(!(b>=0&&b<a.length))throw B.e(B.cd(a,b))
return a[b]},
F(a,b,c){B.r(a).c.a(c)
a.$flags&2&&B.aS(a)
if(!(b>=0&&b<a.length))throw B.e(B.cd(a,b))
a[b]=c},
b6(a,b){var s,r
B.r(a).i("k(1)").a(b)
s=a.length-1
if(s<0)return-1
for(r=s;r>=0;--r){if(!(r<a.length))return B.a(a,r)
if(b.$1(a[r]))return r}return-1},
$ip:1,
$ij:1}
J.bI.prototype={
d7(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+B.bS(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.cB.prototype={}
J.al.prototype={
gv(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=B.aR(q)
throw B.e(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iI:1}
J.aF.prototype={
a3(a,b){var s
B.cc(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gb4(b)
if(this.gb4(a)===s)return 0
if(this.gb4(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gb4(a){return a===0?1/a<0:a<0},
S(a){var s
if(a>=-2147483648&&a<=2147483647)return a|0
if(isFinite(a)){s=a<0?Math.ceil(a):Math.floor(a)
return s+0}throw B.e(B.cU(""+a+".toInt()"))},
cW(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw B.e(B.cU(""+a+".floor()"))},
R(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw B.e(B.cU(""+a+".round()"))},
k(a,b,c){if(this.a3(b,c)>0)throw B.e(B.hN(b))
if(this.a3(a,b)<0)return b
if(this.a3(a,c)>0)return c
return a},
l(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gB(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
b7(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
H(a,b){return(a|0)===a?a/b|0:this.cv(a,b)},
cv(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw B.e(B.cU("Result of truncating division is "+B.l(s)+": "+B.l(a)+" ~/ "+b))},
bp(a,b){var s
if(a>0)s=this.cu(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
cu(a,b){return b>31?0:a>>>b},
gV(a){return B.ax(t.H)},
$ia3:1,
$iz:1,
$iJ:1}
J.aW.prototype={
gV(a){return B.ax(t.S)},
$iV:1,
$ib:1}
J.bK.prototype={
gV(a){return B.ax(t.i)},
$iV:1}
J.ae.prototype={
aJ(a,b){return new B.c9(b,a,0)},
b9(a,b){var s=b.length
if(s>a.length)return!1
return b===a.substring(0,s)},
W(a,b,c){return a.substring(b,B.fE(b,c,a.length))},
bV(a,b){return this.W(a,b,null)},
d6(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return B.a(p,0)
if(p.charCodeAt(0)===133){s=J.fx(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return B.a(p,r)
q=p.charCodeAt(r)===133?J.fy(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
bS(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw B.e(A.b5)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
d2(a,b,c){var s=b-a.length
if(s<=0)return a
return this.bS(c,s)+a},
j(a,b){return B.ih(a,b,0)},
a3(a,b){var s
B.w(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
l(a){return a},
gB(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gV(a){return B.ax(t.N)},
gp(a){return a.length},
n(a,b){B.E(b)
if(!(b>=0&&b<a.length))throw B.e(B.cd(a,b))
return a[b]},
$iV:1,
$ia3:1,
$icM:1,
$id:1}
B.bO.prototype={
l(a){return"LateInitializationError: "+this.a}}
B.cQ.prototype={}
B.aT.prototype={}
B.A.prototype={
gD(a){var s=this
return new B.ap(s,s.gp(s),B.X(s).i("ap<A.E>"))},
ga_(a){return this.gp(this)===0}}
B.ap.prototype={
gv(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s,r=this,q=r.a,p=J.bu(q),o=p.gp(q)
if(r.b!==o)throw B.e(B.a4(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.Y(q,s);++r.c
return!0},
$iI:1}
B.u.prototype={
gp(a){return J.dv(this.a)},
Y(a,b){return this.b.$1(J.fh(this.a,b))}}
B.W.prototype={
gD(a){return new B.bg(J.bw(this.a),this.b,this.$ti.i("bg<1>"))}}
B.bg.prototype={
u(){var s,r
for(s=this.a,r=this.b;s.u();)if(r.$1(s.gv()))return!0
return!1},
gv(){return this.a.gv()},
$iI:1}
B.aU.prototype={}
B.bm.prototype={$r:"+antes,asalto,caidas,derribos,despues,fallados,golpes,intentosDeDerribo,mandaA,minuto,posicion,sumisiones,zonas(1,2,3,4,5,6,7,8,9,10,11,12,13)",$s:6}
B.i.prototype={$r:"+(1,2)",$s:1}
B.au.prototype={$r:"+consejo,tactica(1,2)",$s:2}
B.bn.prototype={$r:"+aire,cabeza,cuerpo,piernas(1,2,3,4)",$s:4}
B.av.prototype={$r:"+accion,acierta,posicion,quien,zona(1,2,3,4,5)",$s:5}
B.aD.prototype={
ga_(a){return this.gp(this)===0},
l(a){return B.dD(this)},
$iM:1}
B.t.prototype={
gp(a){return this.b.length},
gcl(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
a6(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
n(a,b){if(!this.a6(b))return null
return this.b[this.a[b]]},
U(a,b){var s,r,q,p
this.$ti.i("~(1,2)").a(b)
s=this.gcl()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])}}
B.aV.prototype={
ah(){var s=this,r=s.$map
if(r==null){r=new B.b1(s.$ti.i("b1<1,2>"))
B.eR(s.a,r)
s.$map=r}return r},
a6(a){return this.ah().a6(a)},
n(a,b){return this.ah().n(0,b)},
U(a,b){this.$ti.i("~(1,2)").a(b)
this.ah().U(0,b)},
gp(a){return this.ah().a}}
B.bb.prototype={}
B.cS.prototype={
M(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
B.b9.prototype={
l(a){return"Null check operator used on a null value"}}
B.bM.prototype={
l(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
B.c0.prototype={
l(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
B.cL.prototype={
l(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
B.ac.prototype={
l(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+B.f1(r==null?"unknown":r)+"'"},
$ian:1,
gda(){return this},
$C:"$1",
$R:1,
$D:null}
B.bA.prototype={$C:"$0",$R:0}
B.bB.prototype={$C:"$2",$R:2}
B.bZ.prototype={}
B.bX.prototype={
l(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+B.f1(s)+"'"}}
B.aB.prototype={
a0(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof B.aB))return!1
return this.$_target===b.$_target&&this.a===b.a},
gB(a){return(B.dW(this.a)^B.ba(this.$_target))>>>0},
l(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+B.bS(this.a)+"'")}}
B.bV.prototype={
l(a){return"RuntimeError: "+this.a}}
B.a5.prototype={
gp(a){return this.a},
ga_(a){return this.a===0},
ga4(){return new B.ao(this,B.X(this).i("ao<1>"))},
a6(a){var s=this.b
if(s==null)return!1
return s[a]!=null},
n(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.cZ(b)},
cZ(a){var s,r,q=this.d
if(q==null)return null
s=this.cd(q,a)
r=this.b2(s,a)
if(r<0)return null
return s[r].b},
F(a,b,c){var s,r,q=this,p=B.X(q)
p.c.a(b)
p.y[1].a(c)
if(typeof b=="string"){s=q.b
q.bb(s==null?q.b=q.aG():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=q.c
q.bb(r==null?q.c=q.aG():r,b,c)}else q.d_(b,c)},
d_(a,b){var s,r,q,p,o=this,n=B.X(o)
n.c.a(a)
n.y[1].a(b)
s=o.d
if(s==null)s=o.d=o.aG()
r=o.b1(a)
q=s[r]
if(q==null)s[r]=[o.aH(a,b)]
else{p=o.b2(q,a)
if(p>=0)q[p].b=b
else q.push(o.aH(a,b))}},
U(a,b){var s,r,q=this
B.X(q).i("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw B.e(B.a4(q))
s=s.c}},
bb(a,b,c){var s,r=B.X(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.aH(b,c)
else s.b=c},
cm(){this.r=this.r+1&1073741823},
aH(a,b){var s=this,r=B.X(s),q=new B.cH(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else{r=s.f
r.toString
q.d=r
s.f=r.c=q}++s.a
s.cm()
return q},
b1(a){return J.a1(a)&1073741823},
cd(a,b){return a[this.b1(b)]},
b2(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.ak(a[r].a,b))return r
return-1},
l(a){return B.dD(this)},
aG(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$idB:1}
B.cH.prototype={}
B.ao.prototype={
gp(a){return this.a.a},
ga_(a){return this.a.a===0},
gD(a){var s=this.a
return new B.b5(s,s.r,s.e,this.$ti.i("b5<1>"))}}
B.b5.prototype={
gv(){return this.d},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw B.e(B.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iI:1}
B.b3.prototype={
gp(a){return this.a.a},
gD(a){var s=this.a
return new B.b4(s,s.r,s.e,this.$ti.i("b4<1,2>"))}}
B.b4.prototype={
gv(){var s=this.d
s.toString
return s},
u(){var s,r=this,q=r.a
if(r.b!==q.r)throw B.e(B.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new B.aH(s.a,s.b,r.$ti.i("aH<1,2>"))
r.c=s.c
return!0}},
$iI:1}
B.b1.prototype={
b1(a){return B.hQ(a)&1073741823},
b2(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.ak(a[r].a,b))return r
return-1}}
B.dl.prototype={
$1(a){return this.a(a)},
$S:3}
B.dm.prototype={
$2(a,b){return this.a(a,b)},
$S:9}
B.dn.prototype={
$1(a){return this.a(B.w(a))},
$S:10}
B.N.prototype={
l(a){return this.bs(!1)},
bs(a){var s,r,q,p,o,n=this.c9(),m=this.aF(),l=(a?"Record ":"")+"("
for(s=n.length,r="",q=0;q<s;++q,r=", "){l+=r
p=n[q]
if(typeof p=="string")l=l+p+": "
if(!(q<m.length))return B.a(m,q)
o=m[q]
l=a?l+B.ee(o):l+B.l(o)}l+=")"
return l.charCodeAt(0)==0?l:l},
c9(){var s,r=this.$s
while($.d3.length<=r)A.b.m($.d3,null)
s=$.d3[r]
if(s==null){s=this.c2()
A.b.F($.d3,r,s)}return s},
c2(){var s,r,q,p=this.$r,o=p.indexOf("("),n=p.substring(1,o),m=p.substring(o),l=m==="()"?0:m.replace(/[^,]/g,"").length+1,k=B.c(new Array(l),t.f)
for(s=0;s<l;++s)k[s]=s
if(n!==""){r=n.split(",")
s=r.length
for(q=l;s>0;){--q;--s
A.b.F(k,q,r[s])}}k=B.fA(k,!1,t.K)
k.$flags=3
return k}}
B.at.prototype={
aF(){return[this.a,this.b]},
a0(a,b){if(b==null)return!1
return b instanceof B.at&&this.$s===b.$s&&J.ak(this.a,b.a)&&J.ak(this.b,b.b)},
gB(a){return B.ec(this.$s,this.a,this.b,A.E)}}
B.ai.prototype={
aF(){return this.a},
a0(a,b){if(b==null)return!1
return b instanceof B.ai&&this.$s===b.$s&&B.fS(this.a,b.a)},
gB(a){return B.ec(this.$s,B.fB(this.a),A.E,A.E)}}
B.aY.prototype={
l(a){return"RegExp/"+this.a+"/"+this.b.flags},
gbl(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=B.e9(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
aJ(a,b){return new B.c1(this,b,0)},
c5(a,b){var s,r=this.gbl()
if(r==null)r=B.dL(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new B.c8(s)},
$icM:1,
$ifF:1}
B.c8.prototype={
gb8(){return this.b.index},
gaL(){var s=this.b
return s.index+s[0].length},
aw(a){var s=this.b
if(!(a<s.length))return B.a(s,a)
return s[a]},
n(a,b){var s
B.E(b)
s=this.b
if(!(b<s.length))return B.a(s,b)
return s[b]},
$ia7:1,
$ibT:1}
B.c1.prototype={
gD(a){return new B.bh(this.a,this.b,this.c)}}
B.bh.prototype={
gv(){var s=this.d
return s==null?t.F.a(s):s},
u(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.c5(l,s)
if(p!=null){m.d=p
o=p.gaL()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){if(!(q>=0&&q<r))return B.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(n>=0))return B.a(l,n)
s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1},
$iI:1}
B.bY.prototype={
gaL(){return this.a+this.c.length},
n(a,b){B.E(b)
if(b!==0)throw B.e(B.cN(b,null))
return this.c},
aw(a){if(a!==0)B.ce(B.cN(a,null))
return this.c},
$ia7:1,
gb8(){return this.a}}
B.c9.prototype={
gD(a){return new B.ca(this.a,this.b,this.c)}}
B.ca.prototype={
u(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new B.bY(s,o)
q.c=r===q.c?r+1:r
return!0},
gv(){var s=this.d
s.toString
return s},
$iI:1}
B.b7.prototype={}
B.aI.prototype={
gp(a){return a.length},
$ibL:1}
B.b6.prototype={$ip:1,$ij:1}
B.bP.prototype={
gV(a){return A.mu},
n(a,b){B.E(b)
B.ha(b,a,a.length)
return a[b]},
$iV:1}
B.bk.prototype={}
B.bl.prototype={}
B.U.prototype={
i(a){return B.bt(v.typeUniverse,this,a)},
ae(a){return B.eu(v.typeUniverse,this,a)}}
B.c4.prototype={}
B.cb.prototype={
l(a){return B.O(this.a,null)}}
B.c3.prototype={
l(a){return this.a}}
B.bp.prototype={}
B.bi.prototype={
gD(a){var s=this,r=new B.bj(s,s.r,s.$ti.i("bj<1>"))
r.c=s.e
return r},
gp(a){return this.a},
j(a,b){var s=this.c3(b)
return s},
c3(a){var s=this.d
if(s==null)return!1
return this.ca(s[a.gB(0)&1073741823],a)>=0},
ca(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.ak(a[r].a,b))return r
return-1}}
B.bj.prototype={
gv(){var s=this.d
return s==null?this.$ti.c.a(s):s},
u(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw B.e(B.a4(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.i("1?").a(r.a)
s.c=r.b
return!0}},
$iI:1}
B.a6.prototype={
gD(a){return new B.ap(a,this.gp(a),B.aP(a).i("ap<a6.E>"))},
Y(a,b){return this.n(a,b)},
gbJ(a){return this.gp(a)!==0},
j(a,b){var s,r=this.gp(a)
for(s=0;s<r;++s){if(this.n(a,s)===b)return!0
if(r!==this.gp(a))throw B.e(B.a4(a))}return!1},
bO(a,b){var s=B.aP(a)
return new B.W(a,s.i("k(a6.E)").a(b),s.i("W<a6.E>"))},
l(a){return B.dy(a,"[","]")}}
B.F.prototype={
U(a,b){var s,r,q,p=B.X(this)
p.i("~(F.K,F.V)").a(b)
for(s=this.ga4(),s=s.gD(s),p=p.i("F.V");s.u();){r=s.gv()
q=this.n(0,r)
b.$2(r,q==null?p.a(q):q)}},
gp(a){var s=this.ga4()
return s.gp(s)},
ga_(a){var s=this.ga4()
return s.ga_(s)},
l(a){return B.dD(this)},
$iM:1}
B.cK.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=B.l(a)
r.a=(r.a+=s)+": "
s=B.l(b)
r.a+=s},
$S:4}
B.aL.prototype={
l(a){return B.dy(this,"{","}")},
$ip:1,
$idH:1}
B.bo.prototype={}
B.c6.prototype={
n(a,b){var s,r=this.b
if(r==null)return this.c.n(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.co(b):s}},
gp(a){return this.b==null?this.c.a:this.af().length},
ga_(a){return this.gp(0)===0},
ga4(){if(this.b==null){var s=this.c
return new B.ao(s,B.X(s).i("ao<1>"))}return new B.c7(this)},
U(a,b){var s,r,q,p,o=this
t.cQ.a(b)
if(o.b==null)return o.c.U(0,b)
s=o.af()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=B.dd(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw B.e(B.a4(o))}},
af(){var s=t.L.a(this.c)
if(s==null)s=this.c=B.c(Object.keys(this.a),t.s)
return s},
co(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=B.dd(this.a[a])
return this.b[a]=s}}
B.c7.prototype={
gp(a){return this.a.gp(0)},
Y(a,b){var s=this.a
if(s.b==null)s=s.ga4().Y(0,b)
else{s=s.af()
if(!(b<s.length))return B.a(s,b)
s=s[b]}return s},
gD(a){var s=this.a
if(s.b==null){s=s.ga4()
s=s.gD(s)}else{s=s.af()
s=new J.al(s,s.length,B.r(s).i("al<1>"))}return s}}
B.bC.prototype={}
B.bE.prototype={}
B.b2.prototype={
l(a){var s=B.bF(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
B.bN.prototype={
l(a){return"Cyclic error in JSON stringify"}}
B.cC.prototype={
cD(a,b){var s=B.hC(a,this.gcE().a)
return s},
cF(a,b){var s=B.fJ(a,this.gcG().b,null)
return s},
gcG(){return A.bl},
gcE(){return A.bk}}
B.cE.prototype={}
B.cD.prototype={}
B.d1.prototype={
bQ(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=A.d.W(a,r,q)
r=q+1
o=B.D(92)
s.a+=o
o=B.D(117)
s.a+=o
o=B.D(100)
s.a+=o
o=p>>>8&15
o=B.D(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=B.D(o<10?48+o:87+o)
s.a+=o
o=p&15
o=B.D(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=A.d.W(a,r,q)
r=q+1
o=B.D(92)
s.a+=o
switch(p){case 8:o=B.D(98)
s.a+=o
break
case 9:o=B.D(116)
s.a+=o
break
case 10:o=B.D(110)
s.a+=o
break
case 12:o=B.D(102)
s.a+=o
break
case 13:o=B.D(114)
s.a+=o
break
default:o=B.D(117)
s.a+=o
o=B.D(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=B.D(o<10?48+o:87+o)
s.a+=o
o=p&15
o=B.D(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=A.d.W(a,r,q)
r=q+1
o=B.D(92)
s.a+=o
o=B.D(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=A.d.W(a,r,m)},
aB(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw B.e(new B.bN(a,null))}A.b.m(s,a)},
av(a){var s,r,q,p,o=this
if(o.bP(a))return
o.aB(a)
try{s=o.b.$1(a)
if(!o.bP(s)){q=B.ea(a,null,o.gbm())
throw B.e(q)}q=o.a
if(0>=q.length)return B.a(q,-1)
q.pop()}catch(p){r=B.f2(p)
q=B.ea(a,r,o.gbm())
throw B.e(q)}},
bP(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=A.c.l(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.bQ(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.aB(a)
q.d8(a)
s=q.a
if(0>=s.length)return B.a(s,-1)
s.pop()
return!0}else if(t.bC.b(a)){q.aB(a)
r=q.d9(a)
s=q.a
if(0>=s.length)return B.a(s,-1)
s.pop()
return r}else return!1},
d8(a){var s,r,q=this.c
q.a+="["
s=J.bu(a)
if(s.gbJ(a)){this.av(s.n(a,0))
for(r=1;r<s.gp(a);++r){q.a+=","
this.av(s.n(a,r))}}q.a+="]"},
d9(a){var s,r,q,p,o,n,m=this,l={}
if(a.ga_(a)){m.c.a+="{}"
return!0}s=a.gp(a)*2
r=B.cJ(s,null,!1,t.X)
q=l.a=0
l.b=!0
a.U(0,new B.d2(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.bQ(B.w(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return B.a(r,n)
m.av(r[n])}p.a+="}"
return!0}}
B.d2.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
A.b.F(s,r.a++,a)
A.b.F(s,r.a++,b)},
$S:4}
B.d0.prototype={
gbm(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
B.c2.prototype={
l(a){return this.G()},
$iH:1}
B.n.prototype={}
B.by.prototype={
l(a){var s=this.a
if(s!=null)return"Assertion failed: "+B.bF(s)
return"Assertion failed"}}
B.be.prototype={}
B.a2.prototype={
gaE(){return"Invalid argument"+(!this.a?"(s)":"")},
gaD(){return""},
l(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+p,n=s.gaE()+q+o
if(!s.a)return n
return n+s.gaD()+": "+B.bF(s.gb3())},
gb3(){return this.b}}
B.aJ.prototype={
gb3(){return B.dK(this.b)},
gaE(){return"RangeError"},
gaD(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+B.l(q):""
else if(q==null)s=": Not greater than or equal to "+B.l(r)
else if(q>r)s=": Not in inclusive range "+B.l(r)+".."+B.l(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+B.l(r)
return s}}
B.bG.prototype={
gb3(){return B.E(this.b)},
gaE(){return"RangeError"},
gaD(){if(B.E(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gp(a){return this.f}}
B.bf.prototype={
l(a){return"Unsupported operation: "+this.a}}
B.c_.prototype={
l(a){return"UnimplementedError: "+this.a}}
B.bW.prototype={
l(a){return"Bad state: "+this.a}}
B.bD.prototype={
l(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+B.bF(s)+"."}}
B.bQ.prototype={
l(a){return"Out of Memory"},
$in:1}
B.bc.prototype={
l(a){return"Stack Overflow"},
$in:1}
B.cZ.prototype={
l(a){return"Exception: "+this.a}}
B.cA.prototype={
l(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=A.d.W(q,0,75)+"..."
return r+"\n"+q}else return r}}
B.p.prototype={
gp(a){var s,r=this.gD(this)
for(s=0;r.u();)++s
return s},
Y(a,b){var s,r
B.fD(b,"index")
s=this.gD(this)
for(r=b;s.u();){if(r===0)return s.gv();--r}throw B.e(B.e6(b,b-r,this,null,"index"))},
l(a){return B.fs(this,"(",")")}}
B.aH.prototype={
l(a){return"MapEntry("+B.l(this.a)+": "+B.l(this.b)+")"}}
B.b8.prototype={
gB(a){return B.m.prototype.gB.call(this,0)},
l(a){return"null"}}
B.m.prototype={$im:1,
a0(a,b){return this===b},
gB(a){return B.ba(this)},
l(a){return"Instance of '"+B.bS(this)+"'"},
gV(a){return B.i0(this)},
toString(){return this.l(this)}}
B.aM.prototype={
gp(a){return this.a.length},
l(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$ifH:1}
B.c5.prototype={
h(a){if(a<=0||a>4294967296)throw B.e(B.ef(u.c+a))
return Math.random()*a>>>0},
A(){return Math.random()},
L(){return Math.random()<0.5},
$idE:1}
B.as.prototype={
ad(a){var s,r,q,p,o,n,m,l=this,k=4294967296,j=a<0?-1:0
do{s=a>>>0
a=A.f.H(a-s,k)
r=a>>>0
a=A.f.H(a-r,k)
q=(~s>>>0)+(s<<21>>>0)
p=q>>>0
r=(~r>>>0)+((r<<21|s>>>11)>>>0)+A.f.H(q-p,k)>>>0
q=((p^(p>>>24|r<<8))>>>0)*265
s=q>>>0
r=((r^r>>>24)>>>0)*265+A.f.H(q-s,k)>>>0
q=((s^(s>>>14|r<<18))>>>0)*21
s=q>>>0
r=((r^r>>>14)>>>0)*21+A.f.H(q-s,k)>>>0
s=(s^(s>>>28|r<<4))>>>0
r=(r^r>>>28)>>>0
q=(s<<31>>>0)+s
p=q>>>0
o=A.f.H(q-p,k)
q=l.a*1037
n=l.a=q>>>0
m=l.b*1037+A.f.H(q-n,k)>>>0
l.b=m
n=(n^p)>>>0
l.a=n
o=(m^r+((r<<31|s>>>1)>>>0)+o>>>0)>>>0
l.b=o}while(a!==j)
if(o===0&&n===0)l.a=23063
l.O()
l.O()
l.O()
l.O()},
O(){var s=this,r=s.a,q=4294901760*r,p=q>>>0,o=55905*r,n=o>>>0,m=n+p+s.b
r=m>>>0
s.a=r
s.b=A.f.H(o-n+(q-p)+(m-r),4294967296)>>>0},
h(a){var s,r,q,p=this
if(a<=0||a>4294967296)throw B.e(B.ef(u.c+a))
s=a-1
if((a&s)>>>0===0){p.O()
return(p.a&s)>>>0}do{p.O()
r=p.a
q=r%a}while(r-q+a>=4294967296)
return q},
A(){var s,r=this
r.O()
s=r.a
r.O()
return((s&67108863)*134217728+(r.a&134217727))/9007199254740992},
L(){this.O()
return(this.a&1)===0},
$idE:1}
B.dq.prototype={
$1(a){return A.ag.cF(B.hP(t.c.a(A.ag.cD(B.w(a),null))),null)},
$S:0}
B.Y.prototype={
G(){return"Deporte."+this.b}}
B.K.prototype={
G(){return"ConsejoDeEsquina."+this.b}}
B.aE.prototype={}
B.R.prototype={
G(){return"Tactic."+this.b}}
B.o.prototype={
G(){return"FightState."+this.b}}
B.ch.prototype={
gbZ(){var s,r=this,q=r.b
if(q===$){s=new B.as()
s.ad(r.a.h(1073741824))
r.b!==$&&B.dY()
r.b=s
q=s}return q},
bk(a,b,c,d){if(a<=0)return a
if(b==null||c==null)return A.c.R(a/0.45)
return Math.max(a,A.c.R(a/A.c.k(0.42+(b.ok*d-c.to)/180,0.28,0.66)))},
be(){if(this.q)++this.k1
else ++this.k2},
N(){var s,r=this,q=r.ay
if(q===0){q=r.w===1&&r.x===1
s=r.a
s=r.ay=q?5+s.h(55):(r.x-1)*60+1+s.h(59)
q=s}return"(R"+r.w+", "+(""+A.f.H(q,60)+":"+A.d.d2(A.f.l(A.f.b7(q,60)),2,"0"))+")"},
c1(a){if(!this.z||this.as!==a||this.at!=="KO")return""
if(B.hM("")!==A.aa)return""
return"\n\nFr\xedo como el hielo. "+a.b+" ni lo celebra."},
gai(){var s=B.c([0,1,2],t.t)
A.b.bT(s,new B.cx(this))
return s[1]},
a2(a,b,c){var s=a?this.k3:this.k4
if(!(c<3))return B.a(s,c)
A.b.F(s,c,s[c]+b)
return b},
C(a,b){return this.a2(a,b,0)},
bg(a,b){var s
t.a.a(a)
s=this.a.h(a.length)
if(!(s>=0&&s<a.length))return B.a(a,s)
return a[s]},
gb5(){var s,r,q=this,p=q.aY
if(p===$){s=B.L(A.dz,t.d)
A.b.az(s,q.a)
r=A.b.ba(s,0,3)
q.aY!==$&&B.dY()
q.aY=r
p=r}return p},
gd0(){var s,r,q,p=B.c([],t.s)
for(s=this.gb5(),r=s.length,q=0;q<s.length;s.length===r||(0,B.aR)(s),++q)p.push(s[q].a)
return p},
cp(a){var s=this.aZ,r=B.r(s)
return new B.W(s,r.i("k(1)").a(new B.cy(a)),r.i("W<1>")).gp(0)},
gX(){return null},
ga5(){var s,r,q=this,p=q.aM
if(p===$){s=q.gX()
A:{r=null
if(s instanceof B.Y){r=new B.as()
r.ad(q.a.h(1073741824))
r=new B.cY(s,new B.cV(B.cI(t.N,t.aH),r))
break A}if(s==null)break A}q.aM!==$&&B.dY()
p=q.aM=r}return p},
gbi(){var s=1
return s},
bd(a){var s,r,q,p,o,n,m,l,k,j=new B.cj(this),i=B.dR(a)
if(i!=null&&i.a<=5&&j.$1(i)&&this.a.h(100)<45)return i
s=a.Z
A:{if(A.an===s){r=A.jV
break A}if(A.am===s){r=A.fY
break A}if(A.ao===s||A.ap===s||A.aq===s){r=A.bG
break A}r=A.hq
break A}q=B.c([],t.D)
for(p=r.length,o=0;o<p;++o){n=r[o]
if(j.$1(n.a))q.push(n)}m=this.a.h(A.b.au(q,0,new B.ci(),t.S))
for(r=q.length,o=0;o<r;++o){p=q[o]
l=p.a
k=p.b
if(m<k)return l
m-=k}return A.q},
aC(a,b){var s
t.cb.a(b)
s=B.dR(a)
return s!=null&&b.$1(s)?1.1:1},
bt(a,b,c,d){var s,r,q,p=this,o=B.hV(b,c,a.to)
a.y2=A.c.k(a.y2+o.a,0,100)
a.x2=A.c.k(a.x2+0,0,100)
a.xr=A.c.k(a.xr+0,0,100)
a.y1=A.c.k(a.y1+0,0,100)
s=o.c
r=o.d
q=o.e
if(d){p.a7*=s
p.a8*=r
p.aN=q}else{p.a8*=s
p.a7*=r
p.aO=q}},
T(a){var s=this
return a===s.am?s.aq*s.a7:s.ar*s.a8},
br(a){var s,r=A.c.k((a.rx-45)/55,0,1),q=A.f.k(0,0,1),p=a.d
if(p<24)s=0.12
else s=p<27?0.05:0
p=A.c.k(0.34+r*0.46+q*0.2-s,0.15,1)
return 1+(this.a.A()*2-1)*(0.26*(1-p))},
aj(a){var s,r=this,q=r.ac*=0.82
if(a){s=++r.bE
r.bF=0
r.ac=A.c.k(q+(s>=3?0.35:0.2),-1,1)}else{s=++r.bF
r.bE=0
r.ac=A.c.k(q-(s>=3?0.35:0.2),-1,1)}},
cA(a){if(A.d.j(a,"Heavyweight"))return 0.72
if(A.d.j(a,"Light Heavy"))return 0.83
if(A.d.j(a,"Middle"))return 0.91
if(A.d.j(a,"Welter"))return 0.96
if(A.d.j(a,"Feather"))return 1.1
if(A.d.j(a,"Bantam"))return 1.2
if(A.d.j(a,"Fly"))return 1.3
return 1},
gaI(){var s,r=this.w
if(r>=5)s=1.8
else if(r>=4)s=1.55
else if(r>=3)s=1.3
else s=r>=2?1.12:1
return s},
d4(a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this,a3="\n\n*** FIN DEL COMBATE ***"
if(a2.z)return"El combate ya ha terminado."
a2.cV=a2.cU=null
if(!a2.bG){a2.am=a4
a2.e=a6
a2.aq=a2.br(a4)
a2.ar=a2.br(a6)
a2.bG=!0}s=a2.t
a2.r=s===A.t||s===A.u||s===A.k||s===A.o
r=A.c.k(a4.db/100,0.7,1)*B.eP(a4)
q=A.c.k(a6.db/100,0.7,1)*B.eP(a6)
s=a2.c
if(s!=null)r*=B.eZ(s.a)
s=a2.d
if(s!=null)q*=B.eZ(s.a)
p=A.c.k(a4.y2/100,0.3,1)
o=A.c.k(a6.y2/100,0.3,1)
s=a4.E
if(s.j(0,A.az)&&a4.y2<40){a4.y2=40
p=0.4}n=a6.E
if(n.j(0,A.az)&&a6.y2<40){a6.y2=40
o=0.4}m=A.f.k(a4.RG-A.c.S(a2.b_/5),40,100)
if(s.j(0,A.ax)&&a4.x2<15)m=A.f.k(A.c.S(m*1.2),1,100)
l=A.f.k(a6.RG-A.c.S(a2.b0/5),40,100)
if(n.j(0,A.ax)&&a6.x2<15)l=A.f.k(A.c.S(l*1.2),1,100)
s=a2.aN
if(s>0)a4.y2=Math.max(0,a4.y2-s)
s=a2.aO
if(s>0)a6.y2=Math.max(0,a6.y2-s)
if(a2.rx)a4.y2-=0.5
if(a2.ry)a6.y2-=0.5
s=a4.y2
a4.y2=s
s=a6.y2
a6.y2=s
if(a2.x2)a4.y2-=0.8
if(a2.xr)a6.y2-=0.8
s=a2.to?0.75:1
n=a2.aq
k=a2.a7
j=a2.w
i=s*n*k*(1-B.eM(0,j))
s=a2.x1?0.75:1
h=s*a2.ar*a2.a8*(1-B.eM(0,j))
s=a2.c
if(s!=null)i*=B.eU(s.a)
s=a2.d
if(s!=null)h*=B.eU(s.a)
g=a4.ok*i
f=a4.p1
g=g>f?g:f
e=a6.ok*h
d=a6.p1
e=e>d?e:d
s=A.c.k(a2.ac,-1,1)
n=A.c.k(a2.ac,-1,1)
k=a2.a
c=(a4.to*0.35+g*0.4+a4.R8*0.25)*p*r*(1+s*0.07)+k.h(40)
b=(a6.to*0.35+e*0.4+a6.R8*0.25)*o*q*(1-n*0.07)+k.h(40)
if(!(c>b))s=c===b&&k.L()
else s=!0
a2.q=s
if((s?a5:a7)!==A.n)if(s)++a2.aP
else ++a2.aQ
if(a2.r){++a2.p4;++a2.J}else a2.J=0
if(!a2.bu)a2.bu=!0
switch(a2.t.a){case 0:a=a2.cj(a4,a5,p,i,a6,a7,o,h,m,l)
break
case 1:a=a2.cg(a4,a5,p,a6,a7,o,m,l)
break
default:if(a2.q){++a2.fx
a2.P+=5}else{++a2.fy
a2.E+=5}a=a2.ci(a4,a5,p,a6,a7,o,m,l)
break}if(a2.c0(a4,a6,a))return a+a2.c1(a4)+a3
a0=a2.cs(a4,a5,a6,a7)
if(a0!=null){a+="\n"+a0
if(a2.z)return a+a3}a1=a2.cq(a4,a6)
if(a1!=null){a+="\n"+a1
if(a2.z)return a+a3}if(k.h(100)<10)if(!(a2.ga5()!=null))if(a2.y1+a2.y2>30){s=a2.cJ
n=s.length
k=k.h(n)
if(!(k>=0&&k<n))return B.a(s,k)
a+="\n"+s[k]}else if(a2.t===A.h||a2.r){s=a2.cK
n=s.length
k=k.h(n)
if(!(k>=0&&k<n))return B.a(s,k)
a+="\n"+s[k]}s=a2.w
n=a2.x
a2.bY(a4,a6)
return"[R"+s+" | 0"+n+":00] "+a},
cq(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g=this,f=g.t===A.i
for(s=[!0,!1],r=s.length,q=null,p=0;p<r;++p){o=s[p]
n=o?a:b
m=o?g.c:g.d
if(m!=null){l=n.y2
k=B.hL(m.a)
n.y2=A.c.k(l-k,0,100)
continue}l=g.gbZ()
if(l.A()>=0.0034*A.c.k(1+(70-n.ry)/40,0.5,1.8))continue
j=B.ip(l,f,g.r)
i=j===A.N&&l.h(100)<25
h=new B.cG(j,g.w,i)
if(o)g.c=h
else g.d=h
if(i){g.as=o?b:a
g.z=!0
g.at="TKO (Lesi\xf3n)"
g.ax="TKO"
g.I(a,b,"TKO por lesi\xf3n "+g.N())
return"\xa1"+n.b.toUpperCase()+" "+B.eX(j).toUpperCase()+"! No puede apoyar. El \xe1rbitro lo para."}l=q==null?"":q+"\n"
q=l+"\xa1"+n.b+" "+B.eX(j)+"! Sigue, pero ya no es el mismo."}return q},
c0(a,b,c){var s,r=this,q="KO"
if(A.d.j(c,"KO!")||A.d.j(c,"TKO!")||A.d.j(c,"FULMINADO")||A.d.j(c,"APLASTA")||A.d.j(c,"DESTRUCCION")||A.d.j(c,"MASACRE"))if(r.as!=null){r.z=!0
r.at=q
s=A.d.j(c,"TKO")
if(s)r.ax="TKO"
r.I(a,b,s?"TKO "+r.N():"KO "+r.N())
return!0}if(A.d.j(c,"TAPEA")||A.d.j(c,"TAPEAAAAA"))if(r.as!=null){r.z=!0
r.at="SUB"
r.I(a,b,"Sumisi\xf3n por Tap "+r.N())
return!0}if(A.d.j(c,"INCONSCIENTE")||A.d.j(c,"QUEDA SIN SENTIDO"))if(r.as!=null){r.z=!0
r.at="SUB"
r.I(a,b,"Sumisi\xf3n T\xe9cnica "+r.N())
return!0}if(A.d.j(c,"PARADA MEDICA")||A.d.j(c,"MEDICO DETIENE"))if(r.as!=null){r.z=!0
r.at="TKO (Cortes)"
r.I(a,b,"Parada M\xe9dica "+r.N())
return!0}if(a.x2<=0&&r.as==null){r.as=b
r.z=!0
r.at=q
r.I(a,b,"KO "+r.N())
return!0}if(b.x2<=0&&r.as==null){r.as=a
r.z=!0
r.at=q
r.I(a,b,"KO "+r.N())
return!0}if(r.as!=null){r.z=!0
r.at=q
r.ax="TKO"
r.I(a,b,"TKO "+r.N())
return!0}return!1},
cC(a,b,c){var s=this.c4(a,b,c)
return s},
c4(a,b,c){var s,r,q,p,o,n,m=this,l=a.p1,k=a.ok,j=l>k+10,i=k>l+10,h=a.p4>=80
l=a.x2
s=b.x2<40
r=a.y2<35
k=m.ab
q=m.aa
if(c){p=m.gai()
if(!(p<3))return B.a(k,p)
p=k[p]
k=m.gai()
if(!(k<3))return B.a(q,k)
o=p>q[k]}else{p=m.gai()
if(!(p<3))return B.a(q,p)
p=q[p]
q=m.gai()
if(!(q<3))return B.a(k,q)
o=p>k[q]}if(o&&m.w>=2&&!r)return j?A.m:A.l
if(l<40)return j?A.m:A.n
if(s&&h)return A.l
if(s&&j)return A.m
if(r&&i)return A.n
if(j&&!r)return A.m
if(i&&h&&!r)return A.l
n=m.a.h(100)
if(n<50)return A.y
if(n<70)return A.n
if(n<85)return A.l
return A.m},
cj(a,b,c,d,e,f,g,h,a0,a1){var s,r=this,q=r.q,p=q?a:e,o=q?e:a,n=q?b:f,m=q?f:b,l=q?d:h,k=q?a1:a0,j=r.a.h(100),i=p.p1-p.ok
if(i>=15)s=60
else s=i>=5?45:32
if(n===A.m)s+=30
if(p.x2<40)s+=20
if(j<s)return r.c8(p,o,n,m,l,k)
else return r.bh(p,o,n,m,l,k)},
bh(c6,c7,c8,c9,d0,d1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4=this,c5=c8===A.l
if(c5)s=1.4
else s=c8===A.n?0.7:1
r=c9===A.n
if(r)q=1.2
else if(c9===A.y)q=1.08
else{p=c9===A.l?0.88:1
q=p}p=c6.ok
o=c4.a
n=p*d0*(c6.y2/100)+o.h(14)
m=c7.ok*(c7.y2/100)*q*c4.T(c7)+o.h(14)
l=c6.y2
k=c5?5:2.5
c6.y2=l-k*c4.gaI()
j=n-m
i=A.c.k(55+(j+(c6.to-c7.to)*0.45)*1.1,20,88)
l=o.h(100)
k=A.c.S(i)
h=c4.q
if(l<k){c4.aj(h)
g=10+o.h(c5?12:10)
f=3+o.h(6)
if(j>5&&o.h(100)<55){e=A.c.k(c7.p4*0.15,0.5,8)
c6.x2=A.c.k(c6.x2-=e,0.5,100)
if(c4.q){c4.CW=c4.CW+(1+o.h(2))
c5=c4.cy
c4.cy=c5+c4.C(!1,o.L()?1:0)
c4.y2+=e}else{c4.ch=c4.ch+(1+o.h(2))
c5=c4.cx
c4.cx=c5+c4.C(!0,o.L()?1:0)
c4.y1+=e}}c5=g>2?g-1:g
d=c5+A.f.H(f*3,4)
c=3+o.h(8)
b=A.f.k(A.f.H(c,2),1,5)
c5=g+f
if(c4.q){c4.ch+=c5
c4.cx+=d
c4.CW+=c
c4.cy+=b}else{c4.CW+=c5
c4.cy+=d
c4.ch+=c
c4.cx+=b}a=o.h(100)
c5=c4.q
l=a<55
if(l)k=0
else k=a<80?1:2
c4.a2(c5,d,k)
c4.C(!c4.q,b)
a0=A.c.k(j/30,0.72,1)
a1=c6.y2-c7.y2
if(a1>25)a2=1.12
else if(a1>10)a2=1.05
else{if(a1<-25)c5=0.88
else c5=a1<-10?0.94:1
a2=c5}c5=o.A()
k=c6.p4
h=k*s
a3=A.c.k(h*c4.T(c6)/d1*((0.5+c5*1.8)*a0*a2)*g,0,4+h/100*26)
if(c6.E.j(0,A.mb)&&a3>20)a3+=5
a3*=c4.gbi()
if(c4.q)c4.y1+=a3
else c4.y2+=a3
if(l){c7.x2-=a3
c5=A.c.R((25+(80-c7.ry)*0.45)*c4.gbi())
a4=A.f.k(c5,8,45)
if(a3>12&&o.h(100)<a4)return c4.ck(c6,c7,a3,g)
a5=c4.cA(c7.e)
c5=c7.x2
if(c5<=0){c7.x2=0
if(c4.q)++c4.dy
else ++c4.fr
c4.as=c6
return c4.cb(c6,c7)}a6=A.c.k(1-c5/100,0,1)
if(c9===A.l)a7=1.3
else if(r)a7=0.72
else{c5=c9===A.m?1.12:1
a7=c5}a8=A.c.k(1+(100-c7.y2)/90,1,2.1)
c5=c4.w
r=c6.k4
if(r>=0)a9=r/100
else a9=A.c.k(0.345,0,0.95)
r=A.c.k(0.55+a9*0.85+A.c.k((k-p)/45,-0.22,0.3)+c6.gbq(),0.45,1.9)
p=c7.gbH()
l=c4.aC(c6,new B.cn())
b0=A.c.k(a3*3.15*(h/d1)*(0.6+a6*1.7)*a7*a8*(r/p)*(1+(c5-1)*0.1)/a5*l,0,88)
if(o.A()*100<b0){if(c4.q)++c4.dy
else ++c4.fr
if(c7.x2<=15||o.h(100)<18+a6*45+0-(d1-75)/2.2){c4.as=c6
c4.K=c4.bd(c6)
return"TKO! "+c6.b+" derriba a "+c7.b+", se lanza encima y descarga sin respuesta. El \xe1rbitro se tira a pararlo. TKO!"}b1=o.h(100)
if(b1<45)c5=A.k
else c5=b1<80?A.u:A.t
c4.t=c5
c4.r=!0
if(c5===A.k)b2="monta encima"
else b2=c5===A.u?"cae en control lateral":"entra en su guardia"
return"GOLPAZO! "+c6.b+" manda a "+c7.b+" a la lona y SE LANZA ENCIMA: "+b2+" y busca el remate en el suelo."}return c4.ce(c6.b,c7.b,g)}else if(a<80){a3*=c4.aC(c6,new B.co())
c5=c7.xr-=a3
c7.y2=c7.y2-a3*0.9
if(c5<=0){c4.as=c6
c4.K=A.D
b3=c4.a1("ko.higado",c6,c7)
if(typeof b3=="string")return b3
return"TKO! "+c6.b+" entierra su espinilla en el higado de "+c7.b+". Se retuerce de dolor. TKO por golpe al cuerpo!"}return c4.cc(c6.b,c7.b,g)}else{a3*=c4.aC(c6,new B.cp())
c7.y1-=a3
c7.p3=A.f.k(c7.p3-2,1,100)
if(c7.y1<=0){c4.as=c6
c4.K=A.I
b4=c4.a1("ko.patadaBaja",c6,c7)
if(typeof b4=="string")return b4
return"TKO! "+c6.b+" conecta otra patada baja demoledora. La pierna de "+c7.b+" cede. TKO por leg kicks!"}return c4.cf(c6.b,c7.b)}}else{c4.aj(!h);--c7.y2
b5=4+o.h(6)
b6=2+o.h(5)
if(c4.q){c4.CW+=b5
c4.cy=c4.cy+c4.C(!1,1+o.h(3))
c4.ch+=b6
c4.cx=c4.cx+c4.C(!0,o.h(2))}else{c4.ch+=b5
c4.cx=c4.cx+c4.C(!0,1+o.h(3))
c4.CW+=b6
c4.cy=c4.cy+c4.C(!1,o.h(2))}b7=m-n
if(b7>5){b8=A.c.k(b7/50,0.1,0.7)
if(o.A()<b8){b9=c7.p4/c6.RG*(0.8+o.A()*3.5)
if(c7.E.j(0,A.mc))b9*=1.25
c6.x2-=b9
if(!c4.q){++c4.ch
c4.cx=c4.cx+c4.C(!0,1)
c4.y1+=b9}else{++c4.CW
c4.cy=c4.cy+c4.C(!1,1)
c4.y2+=b9}if(c6.x2<=0){c6.x2=0
c4.as=c7
c4.K=c4.gX()===A.U||c4.gX()===A.T?A.x:A.q
c0=c4.a1("contrako",c6,c7)
if(typeof c0=="string")return c0
return"KO! "+c6.b+" lanza un ataque y se come un contragolpe fulminante de "+c7.b+". CAE FULMINADO! KO!"}c1=c4.a1("contra",c6,c7)
if(typeof c1=="string")return c1
return c6.b+" lanza un ataque predicible. "+c7.b+" esquiva y conecta un contragolpe directo al rostro."}}c5=c8===A.n
c2=c4.a1(c5?"estudio":"falla",c6,c7)
if(typeof c2=="string")return c2
r=B.Q("miss")
p=B.r(r)
l=p.i("u<1,d>")
c3=B.L(new B.u(r,p.i("d(1)").a(new B.cq(c4,c6,c7)),l),l.i("A.E"))
if(c5)return"Ambos peleadores rebotan midiendo la distancia. El defensor puntea para mantener el rango."
c5=o.h(c3.length)
if(!(c5>=0&&c5<c3.length))return B.a(c3,c5)
return c3[c5]}},
ck(a,b,c,d){var s,r,q,p,o,n=this,m="ceja",l="nariz",k="MEDICO DETIENE la pelea. ",j=n.bg(A.iZ,null),i=n.q
A.b.m(i?n.p3:n.p2,j)
if(i){A.b.m(n.p1,j)
n.ry=!0
if(A.d.j(j,m))n.x1=!0
if(A.d.j(j,l))n.xr=!0}else{A.b.m(n.ok,j)
n.rx=!0
if(A.d.j(j,m))n.to=!0
if(A.d.j(j,l))n.x2=!0}b.x2-=c
if(A.d.j(j,m))s="La sangre le entra en los ojos y le nubla la vista."
else if(A.d.j(j,l))s="La nariz rota le dificulta respirar y el cardio lo nota."
else s=A.d.j(j,"mejilla")?"La mejilla hinchada reduce su campo visual.":"La sangre cae copiosamente."
if(i&&n.p1.length>=2){if(n.a.A()<0.3){n.as=a
return k+b.b+" sangra profusamente de la "+j+". "+s+" El \xe1rbitro llama al medico que detiene el combate. PARADA MEDICA!"}}else if(!i&&n.ok.length>=2)if(n.a.A()<0.3){n.as=a
return k+b.b+" sangra de la "+j+". "+s+" Parada m\xe9dica ordenada. \xa1PARADA M\xc9DICA!"}if(n.q)n.y1+=c
else n.y2+=c
r=n.gX()==null||n.gX()===A.U||n.gX()===A.T
q=r&&n.a.L()
p=b.b
o=a.b+" abre un corte en la "
return q?o+j+" de "+p+". "+s+" El codazo fue perfecto.":o+j+" de "+p+". "+s+" El golpe rasg\xf3 la piel."},
c8(a,b,c,d,e,f){var s,r,q,p,o=this,n=o.a,m=a.p1*(a.y2/100)*o.T(a)+n.h(34),l=b.p3*(b.y2/100)*(b.y1/100)*o.T(b)+n.h(34),k=d===A.n
if(k)l-=18
if(d===A.m)l+=6
if(c===A.m)m+=9
a.y2=a.y2-5*o.gaI()
b.y2=b.y2-3*o.gaI()
s=o.q
if(s)++o.k1
else ++o.k2
if(m>l+15){o.aj(s)
o.t=A.u
o.J=0
if(o.q){++o.db
o.P+=5}else{++o.dx
o.E+=5}k=B.Q("takedown")
s=B.r(k)
r=s.i("u<1,d>")
q=B.L(new B.u(k,s.i("d(1)").a(new B.cr(o,a,b)),r),r.i("A.E"))
n=n.h(q.length)
if(!(n>=0&&n<q.length))return B.a(q,n)
return q[n]}else if(m>l){o.t=A.t
o.J=0
if(s){++o.db
o.P+=3}else{++o.dx
o.E+=3}return a.b+" agarra la pierna de "+b.b+" y tras un forcejeo lo lleva a la lona."}else if(m>l-10){o.be()
o.t=A.h
return a.b+" dispara el derribo. "+b.b+" defiende y terminan en el clinch contra la reja."}else{o.be()
if(d===A.l)p=45
else p=k?10:15
if(n.h(100)<p){a.x2=a.x2-b.p4/2
if(!o.q)o.cx=o.cx+o.C(!0,1)
else o.cy=o.cy+o.C(!1,1)
if(a.x2<=0){a.x2=0
o.as=b
o.K=A.r
return"KO! "+a.b+" intenta un derribo y se come un rodillazo demoledor de "+b.b+". Cae fulminado. KO!"}return a.b+" intenta un derribo telegrafiado y se come un rodillazo de "+b.b+". Ambos siguen de pie."}o.aj(!o.q)
return a.b+" intenta llevar la pelea al suelo, pero "+b.b+" hace un sprawl y volvemos al centro. "+o.bh(a,b,c,d,e,f)}},
cg(a,b,c,d,e,f,g,a0){var s,r,q,p,o,n,m=this,l=m.a,k=a.p1*c*m.T(a)+l.h(32)>=d.p1*f*m.T(d)+l.h(32),j=k?a:d,i=k?d:a,h=k?a0:g
j.y2-=3
i.y2-=5
if(k){++m.fx
m.P+=2}else{++m.fy
m.E+=2}s=l.h(100)
if(s<25){m.t=A.i
return i.b+" se separa con fuerza y vuelve al centro."}else if(s<35){m.t=A.i
r=m.cL
q=r.length
l=l.h(q)
if(!(l>=0&&l<q))return B.a(r,l)
return r[l]+B.io(" Los separan.")}else if(s<70){p=j.p4/h*(3+l.A()*5)
i.x2-=p
i.xr=i.xr-p/2
if(k){m.ch=m.ch+(11+l.h(8))
m.cx=m.cx+(m.C(!0,4)+m.a2(!0,4,1))
m.y1+=p
m.CW=m.CW+(4+l.h(5))}else{m.CW=m.CW+(11+l.h(8))
m.cy=m.cy+(m.C(!1,4)+m.a2(!1,4,1))
m.y2+=p
m.ch=m.ch+(4+l.h(5))}if(i.x2<=0){i.x2=0
m.as=j
m.K=A.r
return"TKO! "+j.b+" castiga en el clinch con rodillazos devastadores. "+i.b+" no puede mas. TKO!"}r=B.Q("clinch")
q=B.r(r)
o=q.i("u<1,d>")
n=B.L(new B.u(r,q.i("d(1)").a(new B.cw(m,j,i)),o),o.i("A.E"))
l=l.h(n.length)
if(!(l>=0&&l<n.length))return B.a(n,l)
return n[l]}else{m.t=A.u
m.J=0
if(k){++m.db;++m.k1}else{++m.dx;++m.k2}return j.b+" usa un barrido de Judo desde el clinch y lanza a "+i.b+" de espaldas al suelo."}},
ci(a,b,c,d,e,f,g,a0){var s,r,q,p,o=this,n=o.q,m=n?a:d,l=n?d:a,k=n?g:a0,j=n?a0:g,i=m.E.j(0,A.ay)?2.1:3,h=l.E.j(0,A.ay)?3.15:4.5
n=o.a
s=m.p1*c+n.h(40)
r=l.p1*f+n.h(40)
m.y2-=i
l.y2-=h
if(r>s+15){o.t=A.i
o.J=0
return l.b+" explota con las caderas y logra ponerse de pie."}else if(r>s+5){o.t=A.k
o.q=!o.q
o.J=0
return"\xa1REVERSI\xd3N! "+l.b+" hace un puente con las caderas y barre a "+m.b+", invirtiendo posiciones."}q=n.h(100)
p=m.p2>85?36:23
if(q<25&&o.t!==A.o){o.J=0
n=o.t
if(n===A.t){o.t=A.u
return m.b+" pasa la guardia de "+l.b+" y consolida el Control Lateral."}else if(n===A.u){o.t=A.k
return m.b+" logra la Montada Completa (Full Mount). Posici\xf3n dominante."}else if(n===A.k){o.t=A.o
return l.b+" intenta girarse y "+m.b+" le toma la espalda con los ganchos."}}else if(q<25+p)return o.c7(m,l,k,j)
else return o.c6(m,l,j)
o.J=1
return m.b+" mantiene un control asfixiante, minando la energia de "+l.b+"."},
c7(a,a0,a1,a2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d="Mata-Leon (Rear-Naked Choke)",c="Triangulo de Brazo",b="Guillotina"
if(e.q)++e.go
else ++e.id
s=a.p2
r=a.y2
q=a.k4
if(q>=0)p=q/100
else p=A.c.k(0.288,0,0.95)
q=e.a
o=s*(r/100)*A.c.k(0.72+p*0.45+A.c.k((s-a.p1)/55,-0.18,0.25)-a.gbq()*0.7,0.6,1.55)*e.T(a)+q.h(38)
n=a0.p2*(a0.y2/100)*a0.gbH()*e.T(a0)+q.h(38)
a.y2-=6
s=e.J=0
r=e.t
if(r===A.o){m=d
l=!0}else if(r===A.k){l=q.L()
m=l?c:"Armbar"}else{l=q.L()
m=l?b:"Kimura"}k=B.dR(a)
r=k!=null
if(r&&k.a>=9){A:{if(A.ad===k){j=e.t===A.o
break A}if(A.ab===k||A.Q===k){j=e.t===A.k
break A}j=e.t
j=j!==A.o&&j!==A.k
break A}if(j){switch(k.a){case 9:j=d
break
case 10:j=c
break
case 11:j="Armbar"
break
case 12:j=b
break
default:j="Kimura"
break}l=k!==A.Q&&k!==A.ac
m=j}}i=o-n
h=r&&B.eL(m)===k
if(h)s=6
r=h?56:52
g=A.c.k(33+i*0.45+s,2,r)
f=q.A()*100<g
if(f)e.K=B.eL(m)
if(f&&i>30){e.as=a
if(l){s=a.b
r=a0.b
if(q.L())return s+" entierra el "+m+". "+r+" resiste unos segundos pero QUEDA SIN SENTIDO. El \xe1rbitro detiene. Sumisi\xf3n t\xe9cnica!"
else return s+" encaja el "+m+" a la perfeccion. "+r+" TAPEA desesperadamente antes de dormirse. Sumisi\xf3n por tap!"}else return a.b+" encaja el "+m+" con palanca perfecta. "+a0.b+" TAPEAAAAA antes de que el brazo ceda. Sumisi\xf3n!"}else if(f){e.as=a
s=a.b
r=a0.b
if(l)return s+" cierra el "+m+" con toda su fuerza. "+r+" se niega a tapear... QUEDA INCONSCIENTE! El \xe1rbitro para. Sumisi\xf3n t\xe9cnica!"
else return s+" aplica el "+m+" al limite. El ruido es seco. "+r+" TAPEA por el dolor insoportable. Sumisi\xf3n!"}else if(o>n){if(e.q)e.y1+=2
else e.y2+=2
return"Susto inmenso! "+a.b+" intenta el "+m+" casi lo logra, pero "+a0.b+" defiende en el ultimo segundo."}else return a.b+" busca la sumision de forma precipitada. "+a0.b+" defiende comodamente."},
c6(a,b,a0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=e.t,c=d===A.k||d===A.o?1.5:1
d=e.a
s=14+d.h(9)
r=9+d.h(5)
q=5+d.h(6)
p=1+d.h(3)
o=e.t===A.t
if(e.q){e.ch+=s
n=e.cx
m=A.f.H(r,4)
e.cx=n+(e.C(!0,r-m)+e.a2(!0,m,1))
if(o){e.CW+=q
e.cy=e.cy+e.C(!1,p)}}else{e.CW+=s
n=e.cy
m=A.f.H(r,4)
e.cy=n+(e.C(!1,r-m)+e.a2(!1,m,1))
if(o){e.ch+=q
e.cx=e.cx+e.C(!0,p)}}l=a.p4*c/a0*(3+d.A()*8)
b.x2-=l
a.y2-=4
e.J=0
if(e.q)e.y1+=l
else e.y2+=l
n=a.E.j(0,A.ma)?45:30
k=A.f.k(n+A.c.R((80-b.ry)*0.45),10,60)
n=d.h(100)
if(n<k){j=e.bg(B.c(["frente","ceja izquierda","ceja derecha"],t.s),null)
A.b.m(e.q?e.p3:e.p2,j)
if(e.q){A.b.m(e.p1,j)
e.ry=!0
if(A.d.j(j,"ceja"))e.x1=!0}else{A.b.m(e.ok,j)
e.rx=!0
if(A.d.j(j,"ceja"))e.to=!0}}if(b.x2<=0){b.x2=0
e.as=a
e.K=A.aZ
return"DESTRUCCION TOTAL! "+a.b+" desata codos y punos desde arriba. "+b.b+" solo se cubre sin responder. El \xe1rbitro para. TKO!"}n=e.t
if(n===A.k){n=B.Q("mount")
m=B.r(n)
i=m.i("u<1,d>")
h=B.L(new B.u(n,m.i("d(1)").a(new B.ck(e,a,b)),i),i.i("A.E"))
d=d.h(h.length)
if(!(d>=0&&d<h.length))return B.a(h,d)
return h[d]}else if(n===A.o){n=B.Q("backControl")
m=B.r(n)
i=m.i("u<1,d>")
g=B.L(new B.u(n,m.i("d(1)").a(new B.cl(e,a,b)),i),i.i("A.E"))
d=d.h(g.length)
if(!(d>=0&&d<g.length))return B.a(g,d)
return g[d]}else{n=B.Q("guard")
m=B.r(n)
i=m.i("u<1,d>")
f=B.L(new B.u(n,m.i("d(1)").a(new B.cm(e,a,b)),i),i.i("A.E"))
d=d.h(f.length)
if(!(d>=0&&d<f.length))return B.a(f,d)
return f[d]}},
a1(a,b,c){var s=this.ga5()
return s==null?null:s.al(a,B.c([b.b,c.b],t.s))},
ce(a,b,c){var s,r,q,p,o,n=this,m=n.ga5()
if(m==null)s=null
else{r=c===1?"cabeza":"combo"
s=m.al(r,B.c([a,b],t.s))}if(typeof s=="string")return s
m=B.Q("headSingle")
r=B.r(m)
q=r.i("u<1,d>")
p=B.L(new B.u(m,r.i("d(1)").a(new B.ct(n,a,b)),q),q.i("A.E"))
m=B.Q("combo")
r=B.r(m)
q=r.i("u<1,d>")
o=B.L(new B.u(m,r.i("d(1)").a(new B.cu(n,a,b)),q),q.i("A.E"))
m=n.a
if(c===1){m=m.h(p.length)
if(!(m>=0&&m<p.length))return B.a(p,m)
m=p[m]}else{m=m.h(o.length)
if(!(m>=0&&m<o.length))return B.a(o,m)
m=o[m]}return m},
cc(a,b,c){var s,r,q,p=this.ga5(),o=p==null?null:p.al("cuerpo",B.c([a,b],t.s))
if(typeof o=="string")return o
p=B.Q("bodyStrike")
s=B.r(p)
r=s.i("u<1,d>")
q=B.L(new B.u(p,s.i("d(1)").a(new B.cs(this,a,b)),r),r.i("A.E"))
p=this.a.h(q.length)
if(!(p>=0&&p<q.length))return B.a(q,p)
return q[p]},
cf(a,b){var s,r,q,p=this.ga5(),o=p==null?null:p.al("piernas",B.c([a,b],t.s))
if(typeof o=="string")return o
p=B.Q("legKick")
s=B.r(p)
r=s.i("u<1,d>")
q=B.L(new B.u(p,s.i("d(1)").a(new B.cv(this,a,b)),r),r.i("A.E"))
p=this.a.h(q.length)
if(!(p>=0&&p<q.length))return B.a(q,p)
return q[p]},
cb(a,b){var s,r,q,p,o,n,m,l=this,k=l.bd(a),j=l.a1("ko."+k.b,a,b)
if(typeof j=="string"){l.K=k
return j}s=B.Q("ko")
r=B.c([],t.t)
q=s.length
p=31===q
if(p)for(o=0;o<31;++o)if(B.eK(A.J[o])===k)r.push(o)
n=r.length
m=l.a
if(n!==0){n=m.h(n)
if(!(n>=0&&n<r.length))return B.a(r,n)
o=r[n]}else o=m.h(q)
if(r.length===0&&p){if(!(o>=0&&o<31))return B.a(A.J,o)
r=B.eK(A.J[o])}else r=k
l.K=r
if(!(o>=0&&o<q))return B.a(s,o)
q=s[o]
r=B.v(q,"{at}",a.b)
return B.v(r,"{def}",b.b)},
bn(a,b,c){var s,r,q=a.d,p=q>=34?A.c.k(1-(q-33)*0.055,0.62,1):1
q=a.R8
s=A.c.R((12+q*0.12)*p)
r=3+A.c.R(q*0.03)+b
a.y2=A.c.k(a.y2+(s+c),0,100)
a.x2=A.c.k(a.x2+r,0,100)
a.xr=A.c.k(a.xr+r,0,100)
a.y1=A.c.k(a.y1+r,0,100)},
bY(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
if(f.z)return
f.bc()
s=++f.x
if(s>5){f.bo(a,b)
f.cI=f.cH=0
f.x=1;++f.w
f.t=A.i
f.r=!1
f.J=0
f.a8=f.a7=1
f.aO=f.aN=0
s=f.ok.length
r=s>=3||a.x2<10
q=f.p1
p=q.length
o=p>=3||b.x2<10
n=!r
if(!n||o){if(r!==o)m=r
else if(s!==p)m=s>p
else{s=a.x2
p=b.x2
m=s!==p?s<p:f.a.L()}for(s=[m,!m],p=s.length,l=f.a,k=!o,j=0;j<p;++j){i=s[j]
if(f.z)break
if(i&&n)continue
if(!i&&k)continue
if(l.A()>=0.3)continue
f.as=i?b:a
f.z=!0
f.at="TKO (Cortes)"
f.I(a,b,"Parada M\xe9dica al final del R"+(f.w-1))
return}}if(f.z)return
h=0
g=0
f.bn(a,0,0)
f.bn(b,h,g)
if(f.ry&&h>=15&&f.a.L()){f.xr=f.x1=f.ry=!1
A.b.aK(q)}if(f.w>3&&!f.z){f.z=!0
f.c_(a,b)}}},
bc(){var s=this
A.b.m(s.an,(s.y1-s.aR)*1.3+(s.cx-s.aS)*1.25+(s.db-s.aU)*9+(s.P-s.aW)*0.45)
A.b.m(s.a9,(s.y2-s.Z)*1.3+(s.cy-s.aT)*1.25+(s.dx-s.aV)*9+(s.E-s.aX)*0.45)
s.aR=s.y1
s.Z=s.y2
s.aS=s.cx
s.aT=s.cy
s.aU=s.db
s.aV=s.dx
s.aW=s.P
s.aX=s.E},
bj(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=a?i.an:i.a9,g=a?i.a9:i.an
for(s=h.length,r=g.length,q=0,p=0;p<s;++p){o=h[p]
if(!(p<r))return B.a(g,p)
if(o>g[p]+2)++q}r=a?i.y1:i.y2
o=a?i.cx-i.bx:i.cy-i.by
n=a?i.db-i.bv:i.dx-i.bw
m=a?i.dy-i.bz:i.fr-i.bA
l=a?i.go-i.bB:i.id-i.bC
k=a?i.P:i.E
j=a?i.aP:i.aQ
return new B.cF(r,o,n,m,l,k,j,s===0?0:A.b.gbL(h),q)},
bo(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=new B.bU(e.bj(!0),e.bj(!1),e.ao,e.ap)
A.b.m(e.bD,d)
s=t.t
r=B.c([],s)
q=B.c([],s)
for(s=e.aa,p=e.ab,o=e.a,n=0;m=e.gb5(),n<m.length;++n){l=m[n].bM(d,o,0)
k=l.a
j=null
i=l.b
j=i
m=e.ao
if(typeof k!=="number")return k.aA()
h=k-m
m=e.ap
if(typeof j!=="number")return j.aA()
g=j-m
A.b.m(r,h)
A.b.m(q,g)
if(!(n<3))return B.a(s,n)
A.b.F(s,n,s[n]+h)
A.b.F(p,n,p[n]+g)
e.cS+=h
e.cT+=g}A.b.m(e.cQ,r)
A.b.m(e.cR,q)
f="R"+e.w
for(n=0;n<m.length;++n){s=A.b.gbL(m[n].a.split(" "))
if(!(n<r.length))return B.a(r,n)
p=r[n]
if(!(n<q.length))return B.a(q,n)
f+=" | "+s+": "+p+"-"+q[n]}A.b.m(e.cP,f)
e.b_=e.b_+e.y1*0.35
e.b0=e.b0+e.y2*0.35
e.aQ=e.aP=e.E=e.P=e.y2=e.y1=0
e.bx=e.cx
e.by=e.cy
e.bz=e.dy
e.bA=e.fr
e.bv=e.db
e.bw=e.dx
e.bB=e.go
e.bC=e.id
A.b.aK(e.an)
A.b.aK(e.a9)
e.aX=e.aW=e.Z=e.aR=0
e.aS=e.cx
e.aT=e.cy
e.aU=e.db
e.aV=e.dx
e.ap=e.ao=0},
bf(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g=this
for(s=g.ab,r=g.aa,q=0,p=0,o=0,n=0;n<g.gb5().length;++n){if(!(n<3))return B.a(r,n)
m=r[n]
l=s[n]
if(m>l)++q
else if(l>m)++p
else ++o}k=new B.cX(q,p,o).d1(c)
j=k.a
i=null
h=k.b
i=h
if(j==null)s=null
else s=j?a:b
g.as=s
g.cz()
g.at=g.as==null?"DRAW":"DEC"
g.ax=i
g.I(a,b,i)},
c_(a,b){return this.bf(a,b,!1)},
cz(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
for(s=f.bD,r=f.a,q=0;q<10;++q){for(p=s.length,o=0,n=0,m=0;m<s.length;s.length===p||(0,B.aR)(s),++m){l=s[m]
k=A.bv.d5(l,r)
j=k.a
i=null
h=k.b
i=h
g=j
if(typeof g!=="number")return g.aA()
o+=g-l.d
if(typeof i!=="number")return i.aA()
n+=i-l.e}if(o>n)++f.cM
else if(n>o)++f.cN
else ++f.cO}},
cs(a,b,c,d){var s,r,q,p,o,n,m,l=this.a,k=l.L()
for(s=[k,!k],r=s.length,q=0;q<r;++q){p=s[q]
o=p?a:c
n=p?b:d
m=0.012*A.c.k(1.75-o.rx/62,0.55,1.6)
if(n===A.l)m*=1.25
if(o.y2<35)m*=1.4
if(l.A()<m)return this.ct(p,a,c)}return null},
cw(){var s,r=this.a.h(100),q=A.m6.n(0,this.gX())
if(t.j.b(q)){if(r<42)s=0
else if(r<72)s=1
else{s=q.length-1
if(r<90)s=Math.min(2,s)}return A.b.n(q,s)}switch(this.t.a){case 0:if(r<55)s=A.X
else s=r<90?A.v:A.z
break
case 1:if(r<50)s=A.aH
else s=r<75?A.mt:A.v
break
default:if(r<40)s=A.z
else s=r<70?A.aH:A.Y
break}return s},
ct(a,b,c){var s,r,q,p,o,n=this,m="Descalificaci\xf3n",l=n.cw(),k=a?b:c,j=a?c:b,i=n.aZ,h=B.r(i),g=new B.W(i,h.i("k(1)").a(new B.cz(a)),h.i("W<1>")).gp(0)
if(l.d){h=n.a.A()
s=h<(l===A.Y?0.07:0.02)}else s=!1
if(s&&l.e)return n.d3(l,k,j,b,c)
h=l===A.Y?0.35:0.04
r=0.55
if(s||n.cp(a)>=2)q=A.ai
else{p=n.a
if(!(p.A()<h+0))h=g>=1&&p.A()<r
else h=!0
q=h?A.R:A.ah}A.b.m(i,new B.ad(a,q))
o="FALTA: "+l.c+" de "+k.b+"."
if(q===A.ai){n.as=j
n.z=!0
n.at="DQ"
n.ax=m
n.I(b,c,m)
return o+" El \xe1rbitro no lo deja pasar: DESCALIFICACI\xd3N. "+j.b+" gana el combate."}j.y2=A.c.k(j.y2+6,0,100)
if(l===A.X&&n.a.h(100)<30)if(a)n.x1=!0
else n.to=!0
if(q===A.R){if(a)++n.ao
else ++n.ap
return o+" El \xe1rbitro para el combate y le quita un punto en las tres tarjetas."}return o+" El \xe1rbitro para el combate y le avisa: a la pr\xf3xima, punto."},
d3(a,b,c,d,e){var s,r,q,p,o=this
A.b.m(o.aZ,new B.ad(b===d,A.ah))
s=a.c
r=b.b
q="FALTA: "+s+" sin querer de "+r+". "+c.b+" no puede seguir."
o.z=!0
p=o.w
if(p-1>=2){o.bc()
o.bo(d,e)
o.bf(d,e,!0)
return q+" Se va a las tarjetas: decisi\xf3n t\xe9cnica."}o.as=null
o.at="NC"
s="Sin resultado: "+s+" sin querer de "+r+" en el asalto "+p
o.ax=s
o.I(d,e,s)
return q+" A\xfan no se han disputado los asaltos que exige el reglamento: combate sin resultado."},
I(a,b,c){var s,r,q,p,o,n,m,l,k=this,j=k.ok
if(j.length!==0)A.b.bK(j,", ")
j=k.p1
if(j.length!==0)A.b.bK(j,", ")
j=k.at
if(j==="DEC"||j==="DRAW")for(j=k.aa,s=k.ab,r=b.b,q=a.b,p="",o=0;o<3;++o){n=j[o]
m=s[o]
if(n>m)l=A.b.gbI(q.split(" "))
else l=m>n?A.b.gbI(r.split(" ")):"EMPATE"
n=k.gd0()
if(!(o<n.length))return B.a(n,o)
p+=n[o]+": "+j[o]+"-"+s[o]+" ("+l+")\n"}}}
B.cx.prototype={
$2(a,b){var s,r,q,p
B.E(a)
B.E(b)
s=this.a
r=s.aa
if(!(a>=0&&a<3))return B.a(r,a)
q=r[a]
s=s.ab
p=s[a]
if(!(b>=0&&b<3))return B.a(r,b)
return A.f.a3(q-p,r[b]-s[b])},
$S:5}
B.cy.prototype={
$1(a){t.v.a(a)
return a.b===this.a&&a.d===A.R},
$S:6}
B.cj.prototype={
$1(a){var s=this.a.ga5()
s=s==null?null:B.ek(s.a,"ko."+a.b).length!==0
return s!==!1},
$S:1}
B.ci.prototype={
$2(a,b){return B.E(a)+t.bw.a(b).b},
$S:11}
B.cn.prototype={
$1(a){return a.a<=5},
$S:1}
B.co.prototype={
$1(a){return a===A.D},
$S:1}
B.cp.prototype={
$1(a){return a===A.I},
$S:1}
B.cq.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.cr.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.cw.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.ck.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.cl.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.cm.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b.b)
return B.v(s,"{def}",this.c.b)},
$S:0}
B.ct.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b)
return B.v(s,"{def}",this.c)},
$S:0}
B.cu.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b)
return B.v(s,"{def}",this.c)},
$S:0}
B.cs.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b)
return B.v(s,"{def}",this.c)},
$S:0}
B.cv.prototype={
$1(a){var s
B.w(a)
s=B.v(a,"{at}",this.b)
return B.v(s,"{def}",this.c)},
$S:0}
B.cz.prototype={
$1(a){return t.v.a(a).b===this.a},
$S:6}
B.Z.prototype={
G(){return"FightingStyle."+this.b}}
B.a0.prototype={
G(){return"Perk."+this.b}}
B.am.prototype={
gbq(){switch(this.Z.a){case 1:return 0.14
case 2:return 0.12
case 3:return-0.05
case 4:return-0.09
case 5:return-0.13
case 0:return 0}},
gbH(){return A.c.k(1+(this.to-70)/200+(this.rx-65)/280,0.62,1.48)}}
B.q.prototype={
G(){return"ArmaDeFinal."+this.b}}
B.ab.prototype={
G(){return"Apodo."+this.b}}
B.cF.prototype={}
B.bU.prototype={}
B.C.prototype={
ag(a){var s=this.c,r=this.e
return a.a*1.3*s+a.d*26*s+a.b*1.25*this.d+a.c*9*r+a.e*8*r+a.f*0.45*r},
bM(a,b,c){var s,r,q,p,o=this,n=a.b,m=a.c,l=o.ag(n)-o.ag(m),k=l+o.w*(n.w-m.w)+(b.A()-0.5)*(Math.abs(l)*0.1+o.r*2)
if(Math.abs(k)<7)k=k+(n.r-m.r)*1.6*o.f+c*2.5
if(Math.abs(k)<1)k+=(n.f-m.f)*0.15
s=Math.abs(k)
if(s<0.35)return A.md
r=k>0
q=r?n:m
p=o.cn(q,r?m:n,b,s)
return r?new B.i(10,p):new B.i(p,10)},
d5(a,b){return this.bM(a,b,0)},
cn(a,b,c,d){var s,r,q,p=this,o=p.ag(a),n=p.ag(b),m=a.a
if(!(m>=52))s=a.d>=1&&m>=30
else s=!0
if(!s||d<108)return 9
r=n<=o*0.12
m=a.x
q=m>=4
if(r&&q)return a.d>=2&&d>=170&&m===5&&c.A()<p.x?7:8
if(r||q)return c.A()<p.x?8:9
return 9}}
B.G.prototype={
G(){return"TipoFalta."+this.b}}
B.aC.prototype={
G(){return"CastigoFalta."+this.b}}
B.ad.prototype={}
B.cX.prototype={
d1(a){var s,r,q=this,p="Empate T\xe9cnico",o=a?" T\xe9cnica":"",n=q.a
if(n===3)return new B.i(!0,"Decisi\xf3n"+o+" Un\xe1nime")
s=q.b
if(s===3)return new B.i(!1,"Decisi\xf3n"+o+" Un\xe1nime")
r=n===2
if(r&&s===1)return new B.i(!0,"Decisi\xf3n"+o+" Dividida")
s=s===2
if(s&&n===1)return new B.i(!1,"Decisi\xf3n"+o+" Dividida")
if(r&&q.c===1)return new B.i(!0,"Decisi\xf3n"+o+" Mayoritaria")
if(s&&q.c===1)return new B.i(!1,"Decisi\xf3n"+o+" Mayoritaria")
n=q.c
if(n===3)return new B.i(null,a?p:"Empate Un\xe1nime")
if(n===2)return new B.i(null,a?p:"Empate Mayoritario")
return new B.i(null,a?p:"Empate Dividido")}}
B.ah.prototype={
G(){return"ZonaLesionPelea."+this.b}}
B.cG.prototype={
bN(){return B.dC(["zona",this.a.a,"asalto",this.b,"para",this.c],t.N,t.z)}}
B.h.prototype={
G(){return"Accion."+this.b}}
B.x.prototype={
G(){return"Zona."+this.b}}
B.bd.prototype={}
B.de.prototype={
$0(){var s,r,q=this,p=q.a,o=p<q.b
if(o&&p<q.c.length){s=q.c
if(!(p<s.length))return B.a(s,p)
r=s[p]}else r=A.A
p=q.e
return new B.av([B.hh(r,p,q.f,q.r),o,p,q.d,r])},
$S:12}
B.dg.prototype={
$4$acierta(a,b,c,d){return new B.av([b,d,c,a,A.A])},
$3(a,b,c){return this.$4$acierta(a,b,c,!0)},
$S:13}
B.df.prototype={
$2(a,b){var s,r
B.E(a)
B.E(b)
s=this.a.a
r=s[6]
if(!(b>=0&&b<r.length))return B.a(r,b)
r=r[b]
s=s[5]
if(!(b<s.length))return B.a(s,b)
return a+r+s[b]},
$S:5}
B.dh.prototype={
$2(a,b){var s,r,q,p,o,n,m,l,k=this,j=B.c([],t.Y)
for(s=k.e,r=k.d,q=k.c,p=k.a,o=k.b,n=0;n<2;++n){m=o[n]
l=r.length
if(q){if(!(n<l))return B.a(r,n)
l=A.f.H(r[n]+b,2)}else{if(!(n<l))return B.a(r,n)
l=r[n]}A.b.ak(j,B.hj(p,n,a,m,l,s))}A.b.az(j,s)
return j},
$S:14}
B.d8.prototype={
$0(){return A.b.au(this.a,0,new B.d9(),t.S)},
$S:15}
B.d9.prototype={
$2(a,b){return B.E(a)+t.B.a(b).a[0].c+60},
$S:7}
B.da.prototype={
$1(a){return t.B.a(a).a[0].a<=9},
$S:2}
B.d6.prototype={
$1(a){t.B.a(a)
return this.a.$1(a)&&!a.a[1]},
$S:2}
B.d7.prototype={
$1(a){return t.B.a(a).a[0]===A.a8},
$S:2}
B.dk.prototype={
$2(a,b){return B.E(a)+t.B.a(b).a[0].c+60},
$S:7}
B.cg.prototype={}
B.aG.prototype={}
B.cP.prototype={}
B.ds.prototype={
$4(a,b,c,d){var s,r,q,p=this.a,o=p.w,n=a.b
if(B.dO(n))s=o>=n
else s=!1
if(s){p=p.cC(c,d,b===0)
return new B.au(c.y2<50?A.aj:A.S,p)}p=a.a
s=p.length
if(o<=s){r=o-1
if(!(r>=0))return B.a(p,r)
q=p[r]}else q=null
if(q==null){p=this.b
if(!(b<2))return B.a(p,b)
p=p[b]}else p=q
return p},
$S:16}
B.dt.prototype={
$1(a){var s,r,q,p,o=B.c([],t.t),n=this.a
if(!(a<8))return B.a(n,a)
s=this.b
r=0
for(;q=n[a],r<q.length;++r){q=q[r]
p=s[a]
if(!(r<p.length))return B.a(p,r)
o.push(Math.max(0,q-p[r]))}return o},
$S:17}
B.T.prototype={
G(){return"EstiloOnline."+this.b}}
B.cO.prototype={}
B.cV.prototype={
cB(a,b){var s,r,q
t.c1.a(a)
for(s=b+"@",r=0;!1;++r){q=A.M[r]
if(a.a6(s+B.l(q)))return s+B.l(q)}return b},
cY(a,b){var s,r,q,p,o,n,m,l
if(b<=1)return 0
s=this.a
r=s.n(0,a)
if(r==null)r=B.c([],t.t)
q=B.c([],t.t)
for(p=J.bu(r),o=0;o<b;++o)if(!p.j(r,o))q.push(o)
n=q.length
m=this.b
if(n===0)l=m.h(b)
else{n=m.h(n)
if(!(n>=0&&n<q.length))return B.a(q,n)
l=q[n]}q=B.L(p.bO(r,new B.cW(b,l)),t.S)
q.push(l)
p=Math.min(b-1,12)
n=q.length
s.F(0,a,n>p?A.b.bU(q,n-p):q)
return l},
bN(){var s,r,q=B.cI(t.N,t.z)
for(s=this.a,s=new B.b3(s,B.X(s).i("b3<1,2>")).gD(0);s.u();){r=s.d
q.F(0,r.a,r.b)}return q}}
B.cW.prototype={
$1(a){B.E(a)
return a<this.a&&a!==this.b},
$S:18}
B.du.prototype={
$1(a){var s,r,q=a.aw(1)
q.toString
s=B.i7(q)
q=this.a
if(q!=null&&s<q.length){if(!(s>=0&&s<q.length))return B.a(q,s)
r=q[s]}else r=s
if(r<2){q=this.b
if(!(r>=0))return B.a(q,r)
q=q[r]}else{q=a.aw(0)
q.toString}return q},
$S:8}
B.cY.prototype={
al(a,b){var s
t.a.a(b)
s=this.a
return B.ek(s,a).length!==0?B.hY(this.b,A.av,A.m5,s.b+"|"+a,b):null}};(function aliases(){var s=J.ag.prototype
s.bW=s.l})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_1
s(J,"hn","fw",19)
r(B,"hA","hB",8)
r(B,"hT","hb",3)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(B.m,null)
q(B.m,[B.dz,J.bH,B.bb,J.al,B.n,B.cQ,B.p,B.ap,B.bg,B.aU,B.N,B.aD,B.cS,B.cL,B.ac,B.F,B.cH,B.b5,B.b4,B.aY,B.c8,B.bh,B.bY,B.ca,B.U,B.c4,B.cb,B.aL,B.bj,B.a6,B.bC,B.bE,B.d1,B.c2,B.bQ,B.bc,B.cZ,B.cA,B.aH,B.b8,B.aM,B.c5,B.as,B.aE,B.ch,B.am,B.cF,B.bU,B.C,B.ad,B.cX,B.cG,B.bd,B.cg,B.aG,B.cP,B.cO,B.cV,B.cY])
q(J.bH,[J.bJ,J.aX,J.b_,J.aZ,J.b0,J.aF,J.ae])
q(J.b_,[J.ag,J.f,B.b7])
q(J.ag,[J.bR,J.aq,J.af])
r(J.bI,B.bb)
r(J.cB,J.f)
q(J.aF,[J.aW,J.bK])
q(B.n,[B.bO,B.be,B.bM,B.c0,B.bV,B.c3,B.b2,B.by,B.a2,B.bf,B.c_,B.bW,B.bD])
q(B.p,[B.aT,B.W,B.c1,B.c9])
q(B.aT,[B.A,B.ao,B.b3])
q(B.A,[B.u,B.c7])
q(B.N,[B.ai,B.at])
q(B.ai,[B.bm,B.bn,B.av])
q(B.at,[B.i,B.au])
q(B.aD,[B.t,B.aV])
r(B.b9,B.be)
q(B.ac,[B.bA,B.bB,B.bZ,B.dl,B.dn,B.dq,B.cy,B.cj,B.cn,B.co,B.cp,B.cq,B.cr,B.cw,B.ck,B.cl,B.cm,B.ct,B.cu,B.cs,B.cv,B.cz,B.dg,B.da,B.d6,B.d7,B.ds,B.dt,B.cW,B.du])
q(B.bZ,[B.bX,B.aB])
q(B.F,[B.a5,B.c6])
r(B.b1,B.a5)
q(B.bB,[B.dm,B.cK,B.d2,B.cx,B.ci,B.df,B.dh,B.d9,B.dk])
r(B.aI,B.b7)
r(B.bk,B.aI)
r(B.bl,B.bk)
r(B.b6,B.bl)
r(B.bP,B.b6)
r(B.bp,B.c3)
r(B.bo,B.aL)
r(B.bi,B.bo)
r(B.bN,B.b2)
r(B.cC,B.bC)
q(B.bE,[B.cE,B.cD])
r(B.d0,B.d1)
q(B.a2,[B.aJ,B.bG])
q(B.c2,[B.Y,B.K,B.R,B.o,B.Z,B.a0,B.q,B.ab,B.G,B.aC,B.ah,B.h,B.x,B.T])
q(B.bA,[B.de,B.d8])
s(B.bk,B.a6)
s(B.bl,B.aU)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{b:"int",z:"double",J:"num",d:"String",k:"bool",b8:"Null",j:"List",m:"Object",M:"Map",a_:"JSObject"},mangledNames:{},types:["d(d)","k(q)","k(+accion,acierta,posicion,quien,zona(h,k,o,b,x))","@(@)","~(m?,m?)","b(b,b)","k(ad)","b(b,+accion,acierta,posicion,quien,zona(h,k,o,b,x))","d(a7)","@(@,d)","@(d)","b(b,+(q,b))","+accion,acierta,posicion,quien,zona(h,k,o,b,x)()","+accion,acierta,posicion,quien,zona(h,k,o,b,x)(b,h,o{acierta:k})","j<+accion,acierta,posicion,quien,zona(h,k,o,b,x)>(o,b)","b()","+consejo,tactica(K,R)(aG,b,am,am)","j<b>(b)","k(b)","b(@,@)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;":(a,b)=>c=>c instanceof B.i&&a.b(c.a)&&b.b(c.b),"2;consejo,tactica":(a,b)=>c=>c instanceof B.au&&a.b(c.a)&&b.b(c.b),"4;aire,cabeza,cuerpo,piernas":a=>b=>b instanceof B.bn&&B.dX(a,b.a),"5;accion,acierta,posicion,quien,zona":a=>b=>b instanceof B.av&&B.dX(a,b.a),"13;antes,asalto,caidas,derribos,despues,fallados,golpes,intentosDeDerribo,mandaA,minuto,posicion,sumisiones,zonas":a=>b=>b instanceof B.bm&&B.dX(a,b.a)}}
B.fZ(v.typeUniverse,JSON.parse('{"af":"ag","bR":"ag","aq":"ag","bJ":{"k":[],"V":[]},"aX":{"V":[]},"b_":{"a_":[]},"ag":{"a_":[]},"f":{"j":["1"],"a_":[],"p":["1"]},"bI":{"bb":[]},"cB":{"f":["1"],"j":["1"],"a_":[],"p":["1"]},"al":{"I":["1"]},"aF":{"z":[],"J":[],"a3":["J"]},"aW":{"z":[],"b":[],"J":[],"a3":["J"],"V":[]},"bK":{"z":[],"J":[],"a3":["J"],"V":[]},"ae":{"d":[],"a3":["d"],"cM":[],"V":[]},"bO":{"n":[]},"aT":{"p":["1"]},"A":{"p":["1"]},"ap":{"I":["1"]},"u":{"A":["2"],"p":["2"],"A.E":"2"},"W":{"p":["1"]},"bg":{"I":["1"]},"bm":{"ai":[],"N":[]},"i":{"at":[],"N":[]},"au":{"at":[],"N":[]},"bn":{"ai":[],"N":[]},"av":{"ai":[],"N":[]},"aD":{"M":["1","2"]},"t":{"aD":["1","2"],"M":["1","2"]},"aV":{"aD":["1","2"],"M":["1","2"]},"b9":{"n":[]},"bM":{"n":[]},"c0":{"n":[]},"ac":{"an":[]},"bA":{"an":[]},"bB":{"an":[]},"bZ":{"an":[]},"bX":{"an":[]},"aB":{"an":[]},"bV":{"n":[]},"a5":{"F":["1","2"],"dB":["1","2"],"M":["1","2"],"F.K":"1","F.V":"2"},"ao":{"p":["1"]},"b5":{"I":["1"]},"b3":{"p":["aH<1,2>"]},"b4":{"I":["aH<1,2>"]},"b1":{"a5":["1","2"],"F":["1","2"],"dB":["1","2"],"M":["1","2"],"F.K":"1","F.V":"2"},"at":{"N":[]},"ai":{"N":[]},"aY":{"fF":[],"cM":[]},"c8":{"bT":[],"a7":[]},"c1":{"p":["bT"]},"bh":{"I":["bT"]},"bY":{"a7":[]},"c9":{"p":["a7"]},"ca":{"I":["a7"]},"b7":{"a_":[]},"aI":{"bL":["1"],"a_":[]},"b6":{"a6":["b"],"j":["b"],"bL":["b"],"a_":[],"p":["b"],"aU":["b"]},"bP":{"a6":["b"],"j":["b"],"bL":["b"],"a_":[],"p":["b"],"aU":["b"],"V":[],"a6.E":"b"},"c3":{"n":[]},"bp":{"n":[]},"bi":{"aL":["1"],"dH":["1"],"p":["1"]},"bj":{"I":["1"]},"F":{"M":["1","2"]},"aL":{"dH":["1"],"p":["1"]},"bo":{"aL":["1"],"dH":["1"],"p":["1"]},"c6":{"F":["d","@"],"M":["d","@"],"F.K":"d","F.V":"@"},"c7":{"A":["d"],"p":["d"],"A.E":"d"},"b2":{"n":[]},"bN":{"n":[]},"z":{"J":[],"a3":["J"]},"b":{"J":[],"a3":["J"]},"j":{"p":["1"]},"J":{"a3":["J"]},"bT":{"a7":[]},"d":{"a3":["d"],"cM":[]},"c2":{"H":[]},"by":{"n":[]},"be":{"n":[]},"a2":{"n":[]},"aJ":{"n":[]},"bG":{"n":[]},"bf":{"n":[]},"c_":{"n":[]},"bW":{"n":[]},"bD":{"n":[]},"bQ":{"n":[]},"bc":{"n":[]},"aM":{"fH":[]},"c5":{"dE":[]},"as":{"dE":[]},"Y":{"H":[]},"K":{"H":[]},"R":{"H":[]},"o":{"H":[]},"Z":{"H":[]},"a0":{"H":[]},"q":{"H":[]},"ab":{"H":[]},"G":{"H":[]},"aC":{"H":[]},"ah":{"H":[]},"h":{"H":[]},"x":{"H":[]},"T":{"H":[]},"fr":{"j":["b"],"p":["b"]}}'))
B.fY(v.typeUniverse,JSON.parse('{"aT":1,"aI":1,"bo":1,"bC":2,"bE":2}'))
var u={c:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=B.aa
return{W:s("a3<@>"),_:s("K"),M:s("t<d,j<d>>"),C:s("n"),r:s("T"),v:s("ad"),Z:s("an"),e:s("p<@>"),J:s("f<iq>"),E:s("f<T>"),G:s("f<ad>"),l:s("f<it>"),x:s("f<j<m>>"),O:s("f<j<z>>"),p:s("f<j<b>>"),f:s("f<m>"),w:s("f<+antes,asalto,caidas,derribos,despues,fallados,golpes,intentosDeDerribo,mandaA,minuto,posicion,sumisiones,zonas(j<+aire,cabeza,cuerpo,piernas(z,z,z,z)>,b,j<b>,j<b>,j<+aire,cabeza,cuerpo,piernas(z,z,z,z)>,j<b>,j<b>,j<b>,k,b,o,j<b>,j<j<b>>)>"),D:s("f<+(q,b)>"),V:s("f<+aire,cabeza,cuerpo,piernas(z,z,z,z)>"),Y:s("f<+accion,acierta,posicion,quien,zona(h,k,o,b,x)>"),cA:s("f<bU>"),s:s("f<d>"),k:s("f<bd>"),q:s("f<G>"),U:s("f<x>"),n:s("f<z>"),b:s("f<@>"),t:s("f<b>"),Q:s("f<+consejo,tactica(K,R)?>"),T:s("aX"),m:s("a_"),g:s("af"),da:s("bL<@>"),d:s("C"),a:s("j<d>"),j:s("j<@>"),aH:s("j<b>"),c1:s("M<d,m>"),c:s("M<d,@>"),bC:s("M<@,@>"),P:s("b8"),K:s("m"),o:s("a0"),cY:s("iu"),cD:s("+()"),bw:s("+(q,b)"),b0:s("+consejo,tactica(K,R)"),B:s("+accion,acierta,posicion,quien,zona(h,k,o,b,x)"),F:s("bT"),N:s("d"),bj:s("d(a7)"),R:s("V"),cr:s("aq"),aV:s("x"),y:s("k"),cb:s("k(q)"),i:s("z"),z:s("@"),S:s("b"),bc:s("e5<b8>?"),aQ:s("a_?"),L:s("j<@>?"),h:s("M<d,@>?"),X:s("m?"),aD:s("d?"),A:s("d(a7)?"),u:s("k?"),I:s("z?"),a3:s("b?"),ae:s("J?"),H:s("J"),cQ:s("~(d,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
A.bh=J.bH.prototype
A.b=J.f.prototype
A.f=J.aW.prototype
A.c=J.aF.prototype
A.d=J.ae.prototype
A.bi=J.af.prototype
A.bj=J.b_.prototype
A.aA=J.bR.prototype
A.a_=J.aq.prototype
A.aM=new B.h(1100,10,"derribo")
A.aN=new B.h(1500,13,"caida")
A.a1=new B.h(1800,12,"intentoDeSumision")
A.aO=new B.h(2500,18,"finDeLaPelea")
A.aP=new B.h(380,0,"jab")
A.a2=new B.h(400,9,"golpeEnElSuelo")
A.H=new B.h(420,1,"directo")
A.O=new B.h(460,2,"gancho")
A.a3=new B.h(460,4,"codo")
A.P=new B.h(480,3,"uppercut")
A.aQ=new B.h(500,15,"separacion")
A.a4=new B.h(520,6,"patadaBaja")
A.a5=new B.h(560,5,"rodilla")
A.a6=new B.h(600,14,"clinch")
A.aR=new B.h(640,7,"patadaCuerpo")
A.aS=new B.h(700,17,"pase")
A.a7=new B.h(720,8,"patadaAlta")
A.a8=new B.h(800,11,"derriboParado")
A.a9=new B.h(800,16,"levantarse")
A.aT=new B.h(900,19,"alSuelo")
A.aU=new B.ab(0,"theGreat")
A.aV=new B.ab(1,"matador")
A.aW=new B.ab(2,"notorious")
A.aX=new B.ab(3,"rocky")
A.aa=new B.ab(4,"iceman")
A.q=new B.q(0,"cruzado")
A.B=new B.q(1,"gancho")
A.ab=new B.q(10,"triangulo")
A.Q=new B.q(11,"armbar")
A.aY=new B.q(12,"guillotina")
A.ac=new B.q(13,"kimura")
A.C=new B.q(2,"uppercut")
A.w=new B.q(3,"patadaAlta")
A.r=new B.q(4,"rodilla")
A.x=new B.q(5,"codo")
A.D=new B.q(6,"higado")
A.I=new B.q(7,"patadaBaja")
A.aZ=new B.q(8,"gnp")
A.ad=new B.q(9,"mataleon")
A.ae=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
A.b_=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
A.b4=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
A.b0=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
A.b3=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
A.b2=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
A.b1=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
A.af=function(hooks) { return hooks; }

A.ag=new B.cC()
A.b5=new B.bQ()
A.my=new B.cO()
A.E=new B.cQ()
A.b6=new B.c5()
A.ah=new B.aC(0,"aviso")
A.R=new B.aC(1,"punto")
A.ai=new B.aC(2,"descalificacion")
A.aj=new B.K(0,"respira")
A.S=new B.K(3,"ajuste")
A.T=new B.Y(17,"lethwei")
A.U=new B.Y(3,"muayThai")
A.bY=s([1,1,1,1,0,0,0,1],t.t)
A.ak=new B.T(A.bY,0,"completo")
A.i=new B.o(0,"standing")
A.h=new B.o(1,"clinch")
A.t=new B.o(2,"groundGuard")
A.u=new B.o(3,"groundSideControl")
A.k=new B.o(4,"groundMount")
A.o=new B.o(5,"groundBack")
A.al=new B.Z(0,"allAround")
A.am=new B.Z(1,"striker")
A.an=new B.Z(2,"kickboxer")
A.ao=new B.Z(3,"wrestler")
A.ap=new B.Z(4,"grappler")
A.aq=new B.Z(5,"bjj")
A.bk=new B.cD(null)
A.bl=new B.cE(null)
A.bv=new B.C("",1,1,1,1,34,0.25,0.35)
A.iS=s([],t.Q)
A.bz=new B.aG(A.iS,null)
A.aB=new B.i(A.q,35)
A.aC=new B.i(A.B,25)
A.aE=new B.i(A.r,15)
A.aD=new B.i(A.C,10)
A.aF=new B.i(A.x,10)
A.mn=new B.i(A.w,5)
A.bG=s([A.aB,A.aC,A.aE,A.aD,A.aF,A.mn],t.D)
A.J=s(["\xa1KO! {at} conecta un HIGH KICK espectacular. {def} CAE FULMINADO. \xa1NOCAUT DEL A\xd1O!","\xa1KO! {at} finta el derribo, {def} baja la guardia y recibe un UPPERCUT INFERNAL. \xa1NOCAUT!","\xa1KO! {at} suelta un OVERHAND al contragolpe. {def} cae con la mirada perdida. \xa1\xc9PICO!","\xa1KO! {at} clava un CODO VOLADOR en el temporal de {def}. \xa1NOCAUT BRUTAL!","\xa1KO! Combinaci\xf3n devastadora de {at}. \xa1El \xfaltimo golpe apaga las luces de {def}!","\xa1KO! {at} lanza un HEAD KICK giratorio a la mand\xedbula. \xa1{def} cae a plomo!","\xa1KO! RODILLA VOLADORA de {at} al rostro de {def}. Brutal. \xa1El \xe1rbitro para en el acto!","\xa1KO! CROSS PERFECTO de {at} por encima de la guardia. {def} cae en plancha. \xa1NOCAUT!","\xa1KO! {at} mete un OVERHAND DE DERECHA con toda la cadera. {def} en tierra. \xa1Se acab\xf3!","\xa1KO! Uppercut, hook y overhand de {at}. La \xfaltima mano apaga las luces. \xa1NOCAUT!","\xa1KO! {at} sale de \xe1ngulo y clava un GANCHO PERFECTO. \xa1{def} no supo de d\xf3nde vino!","\xa1KO! CODO al ment\xf3n de {at}. {def} se derrumba en espiral. \xa1NOCAUT T\xc9CNICO!","\xa1KO! {at} conecta un RODILLAZO VOLADOR cuando {def} disparaba el derribo. \xa1ESPECTACULAR!","\xa1KO! SPINNING BACK KICK de {at} al h\xedgado. {def} colapsa sin poder respirar. \xa1BRUTAL!","\xa1KO! {at} clava un HIGH KICK en la mand\xedbula. \xa1{def} ya estaba fuera antes de tocar el suelo!","\xa1KO! STRAIGHT PERFECTO de {at} entre las manos de {def}. Cae de rodillas. \xa1NOCAUT!","\xa1KO! {at} conecta el gancho trasero con rotaci\xf3n total de caderas. \xa1GOLPE DE PODER!","\xa1KO! PROYECCI\xd3N de {at} y {def} aterriza de nuca. El \xe1rbitro para sin contar. \xa1TKO!","\xa1KO! {at} conecta un overhand de reverso inesperado. {def} no estaba preparado. \xa1NOCAUT!","\xa1KO! Serie al cuerpo de {at} \u2014 \xa1el \xfaltimo uppercut sella el nocaut cuando {def} baja las manos!","\xa1KO! {at} dispara jab, cross y HEAD KICK. \xa1La patada final hace el silencio en la arena!","\xa1KO! {at} entra al clinch y mete un codo por dentro que dobla a {def}. \xa1ACABADO!","\xa1KO! {at} clava un uppercut al h\xedgado. {def} colapsa hacia delante. \xa1TKO por cuerpo!","\xa1KO! GANCHO CIRCULAR de {at} directo al o\xeddo. \xa1{def} pierde el equilibrio y cae!","\xa1KO! {at} conecta jab y doble overhand. El segundo hace el da\xf1o letal. \xa1NOCAUT!","\xa1KO! {at} cuela un gancho de izquierda por encima del jab. {def} cae de lado. \xa1NOCAUT!","\xa1KO! {def} se lanza a por todas y {at} le espera con el contragolpe perfecto. \xa1SE ACAB\xd3!","\xa1KO! Patada a la cabeza de {at} con la pierna adelantada. {def} no la vio venir. \xa1NOCAUT!","\xa1KO! {at} encadena tres manos contra la reja y la \xfaltima deja a {def} sentado. \xa1NOCAUT!","\xa1KO! Un solo golpe: el cruzado de {at} entra limpio y {def} cae de espaldas. \xa1HIST\xd3RICO!","\xa1KO! {at} rompe el clinch con un codo de salida. {def} se derrumba. \xa1NOCAUT!"],t.s)
A.by=new B.C("Marta Quiroga",1,1,1,1,40,0.25,0.35)
A.bm=new B.C("Ed Lindqvist",1.3,0.8,1,1,40,0.25,0.5)
A.bx=new B.C("Rhys Calloway",0.8,1.35,0.9,1,40,0.25,0.35)
A.bt=new B.C("Hana Sato",1,0.9,1.4,1,40,0.25,0.3)
A.br=new B.C("Viktor Beck",1,1,0.9,2,40,0.4,0.35)
A.bn=new B.C("In\xeas Moura",1,1,1,1,34,0.25,0.35)
A.bo=new B.C("Dale Pruitt",1,1,1.25,1,56,0.5,0.35)
A.bw=new B.C("Noor Haddad",1.25,0.85,1,1,36,0.25,0.45)
A.bu=new B.C("Callum Reid",1,1,1,1,42,0.6,0.35)
A.bp=new B.C("Olga Serrano",0.85,1.3,1,1,40,0.25,0.25)
A.bq=new B.C("Tomasz Wrona",1.1,1,0.85,1.8,40,0.25,0.35)
A.bs=new B.C("Priya Nair",1,1,1,1,33,0.25,0.15)
A.dz=s([A.by,A.bm,A.bx,A.bt,A.br,A.bn,A.bo,A.bw,A.bu,A.bp,A.bq,A.bs],B.aa("f<C>"))
A.y=new B.R(0,"balanced")
A.l=new B.R(1,"seekKnockout")
A.m=new B.R(2,"takedownHeavy")
A.n=new B.R(3,"keepDistance")
A.as=s([A.y,A.l,A.m,A.n],B.aa("f<R>"))
A.b7=new B.K(1,"presion")
A.b8=new B.K(2,"cuidado")
A.f1=s([A.aj,A.b7,A.b8,A.S],B.aa("f<K>"))
A.mj=new B.i(A.C,15)
A.mk=new B.i(A.w,10)
A.mr=new B.i(A.x,8)
A.mp=new B.i(A.r,7)
A.fY=s([A.aB,A.aC,A.mj,A.mk,A.mr,A.mp],t.D)
A.mf=new B.i(A.q,30)
A.mh=new B.i(A.B,20)
A.ml=new B.i(A.w,15)
A.mi=new B.i(A.C,12)
A.mo=new B.i(A.r,12)
A.mq=new B.i(A.x,11)
A.hq=s([A.mf,A.mh,A.ml,A.mi,A.mo,A.mq],t.D)
A.au=s([A.al,A.am,A.an,A.ao,A.ap,A.aq],B.aa("f<Z>"))
A.A=new B.x(0,"cabeza")
A.aK=new B.x(1,"cuerpo")
A.aL=new B.x(2,"piernas")
A.hS=s([A.A,A.aK,A.aL],t.U)
A.M=s([],t.s)
A.iR=s([],t.b)
A.iQ=s([],t.Y)
A.iT=s(["equilibrado","ko","derribo","distancia"],t.s)
A.iZ=s(["ceja izquierda","ceja derecha","nariz","mejilla","frente"],t.s)
A.mm=new B.i(A.w,30)
A.me=new B.i(A.q,20)
A.mg=new B.i(A.B,15)
A.jV=s([A.mm,A.me,A.aE,A.mg,A.aF,A.aD],t.D)
A.d7=s([5,-3,0,0,3,0,0,0],t.t)
A.bf=new B.T(A.d7,1,"striker")
A.iI=s([5,-4,0,0,2,2,0,0],t.t)
A.be=new B.T(A.iI,2,"kickboxer")
A.lf=s([-2,4,0,0,0,3,0,0],t.t)
A.bd=new B.T(A.lf,3,"wrestler")
A.l7=s([0,6,2,0,-3,0,0,0],t.t)
A.bg=new B.T(A.l7,4,"grappler")
A.bI=s([0,4,7,0,0,0,-6,0],t.t)
A.bc=new B.T(A.bI,5,"bjj")
A.li=s([A.ak,A.bf,A.be,A.bd,A.bg,A.bc],t.E)
A.m8={headSingle:0,bodyStrike:1,ko:2,combo:3,legKick:4,takedown:5,mount:6,backControl:7,guard:8,crowdCheer:9,crowdBoo:10,refWarning:11,clinch:12,miss:13}
A.aw={es:0,en:1,fr:2,de:3,pt:4,ja:5,ko:6,ru:7}
A.dk=s(["{at} dispara jab al ment\xf3n de {def}. Seco, preciso, limpio.","{at} conecta uppercut que levanta la barbilla de {def}. Buen golpe.","{at} sorprende con volado rasante a la sien. {def} lo siente.","{at} mete directo limpio que hace retroceder a {def} dos pasos.","{at} conecta codo volador que abre la guardia de {def}.","{at} clava rodilla al rostro de {def}. Impacto salvaje.","{at} dispara teip que frena en seco el avance de {def}.","{at} conecta patada giratoria al lateral del cr\xe1neo de {def}.","{at} cuela un jab al ojo de {def}. Parpadea y retrocede.","{at} sale de \xe1ngulo y clava un gancho corto a la sien de {def}.","{at} remata la entrada de {def} con un directo a la nariz. Le frena en seco.","{at} amaga abajo y sube con una patada alta que roza la oreja de {def}.","{at} mete el gancho de izquierda justo cuando {def} cambia la guardia.","{at} dispara un superman punch. Llega de lleno a la cara de {def}.","{at} acierta un codo giratorio de refil\xf3n. {def} se lleva la mano a la ceja.","{at} contragolpea con un cruzado seco. A {def} se le doblan un instante las rodillas."],t.s)
A.kf=s(["{at} snaps a jab onto {def}'s chin. Sharp, precise, clean.","{at} lands an uppercut that lifts {def}'s chin. Good shot.","{at} surprises with a looping shot to the temple. {def} felt that.","{at} drills a straight right that walks {def} back two steps.","{at} lands a flying elbow that splits {def}'s guard open.","{at} buries a knee into {def}'s face. Savage impact.","{at} fires a teep that stops {def} dead in his tracks.","{at} lands a spinning kick to the side of {def}'s skull.","{at} sneaks a jab into {def}'s eye. He blinks and backs off.","{at} steps off at an angle and plants a short hook on {def}'s temple.","{at} meets {def}'s entry with a straight to the nose. Stops him cold.","{at} feints low and comes up with a high kick that clips {def}'s ear.","{at} lands the left hook just as {def} switches stance.","{at} launches a superman punch. It lands flush on {def}'s face.","{at} grazes {def} with a spinning elbow. He reaches for his eyebrow.","{at} counters with a crisp cross. {def}'s knees dip for a moment."],t.s)
A.dr=s(["{at} claque un jab sur le menton de {def}. Sec, pr\xe9cis, net.","{at} place un uppercut qui rel\xe8ve le menton de {def}. Beau coup.","{at} surprend avec un crochet \xe0 la tempe. {def} l'a senti.","{at} envoie un direct qui fait reculer {def} de deux pas.","{at} place un coude saut\xe9 qui ouvre la garde de {def}.","{at} plante un genou au visage de {def}. Impact sauvage.","{at} envoie un teep qui stoppe net l'avanc\xe9e de {def}.","{at} place un coup de pied retourn\xe9 sur le cr\xe2ne de {def}."],t.s)
A.ct=s(["{at} setzt einen Jab auf {def}s Kinn. Trocken, pr\xe4zise, sauber.","{at} landet einen Uppercut, der {def}s Kinn hochrei\xdft. Guter Treffer.","{at} \xfcberrascht mit einem Schwinger an die Schl\xe4fe. {def} sp\xfcrt das.","{at} zieht eine Gerade durch, {def} weicht zwei Schritte zur\xfcck.","{at} trifft mit einem Sprungellbogen und \xf6ffnet {def}s Deckung.","{at} rammt ein Knie in {def}s Gesicht. Brutaler Einschlag.","{at} setzt einen Teep, der {def}s Vormarsch abrupt stoppt.","{at} landet einen Drehkick an {def}s Schl\xe4fe."],t.s)
A.fD=s(["{at} encaixa um jab no queixo de {def}. Seco, preciso, limpo.","{at} acerta um cruzado que levanta o queixo de {def}. Belo golpe.","{at} surpreende com um golpe rasante na t\xeampora. {def} sentiu.","{at} mete um direto que faz {def} recuar dois passos.","{at} acerta um cotovelo voador que abre a guarda de {def}.","{at} crava um joelho no rosto de {def}. Impacto brutal.","{at} solta um teep que trava o avan\xe7o de {def}.","{at} acerta um chute rodado na lateral do cr\xe2nio de {def}.","{at} encaixa um jab no olho de {def}. Ele pisca e recua.","{at} sai em \xe2ngulo e crava um gancho curto na t\xeampora de {def}.","{at} pega a entrada de {def} com um direto no nariz. Para ele na hora.","{at} finta embaixo e sobe com um chute alto que raspa a orelha de {def}.","{at} acerta o gancho de esquerda bem quando {def} troca a base.","{at} dispara um superman punch. Pega em cheio no rosto de {def}.","{at} acerta uma cotovelada girat\xf3ria de rasp\xe3o. {def} leva a m\xe3o \xe0 sobrancelha.","{at} contra-ataca com um direto seco. Os joelhos de {def} dobram por um instante."],t.s)
A.hd=s(["{at} \u306e\u30b8\u30e3\u30d6\u304c {def} \u306e\u984e\u3092\u6349\u3048\u308b\u3002\u92ed\u304f\u3001\u6b63\u78ba\u3060\u3002","{at} \u306e\u30a2\u30c3\u30d1\u30fc\u304c {def} \u306e\u984e\u3092\u8df3\u306d\u4e0a\u3052\u308b\u3002\u3044\u3044\u4e00\u6483\u3060\u3002","{at} \u306e\u30d5\u30c3\u30af\u304c\u3053\u3081\u304b\u307f\u3092\u53e9\u304f\u3002{def} \u306b\u52b9\u3044\u305f\u3002","{at} \u306e\u30b9\u30c8\u30ec\u30fc\u30c8\u3067 {def} \u304c\u4e8c\u6b69\u4e0b\u304c\u308b\u3002","{at} \u306e\u98db\u3073\u8098\u304c {def} \u306e\u30ac\u30fc\u30c9\u3092\u3053\u3058\u958b\u3051\u308b\u3002","{at} \u306e\u819d\u304c {def} \u306e\u9854\u9762\u306b\u7a81\u304d\u523a\u3055\u308b\u3002\u5f37\u70c8\u3060\u3002","{at} \u306e\u30c6\u30a4\u30fc\u30d7\u304c {def} \u306e\u524d\u9032\u3092\u5b8c\u5168\u306b\u6b62\u3081\u308b\u3002","{at} \u306e\u56de\u8ee2\u8e74\u308a\u304c {def} \u306e\u5074\u982d\u90e8\u3092\u6349\u3048\u305f\u3002"],t.s)
A.jP=s(["{at}\uc758 \uc7bd\uc774 {def}\uc758 \ud131\uc5d0 \uaf42\ud78c\ub2e4. \ub0a0\uce74\ub86d\uace0 \uc815\ud655\ud558\ub2e4.","{at}\uc758 \uc5b4\ud37c\ucef7\uc774 {def}\uc758 \ud131\uc744 \ub4e4\uc5b4 \uc62c\ub9b0\ub2e4. \uc88b\uc740 \ud0c0\uaca9.","{at}\uc774 \uad00\uc790\ub180\uc774\uc5d0 \ud6c5\uc744 \uaf42\ub294\ub2e4. {def}\uc774 \ub290\uaf08\ub2e4.","{at}\uc758 \uc2a4\ud2b8\ub808\uc774\ud2b8\uc5d0 {def}\uc774 \ub450 \uac78\uc74c \ubb3c\ub7ec\ub09c\ub2e4.","{at}\uc758 \ud50c\ub77c\uc789 \uc5d8\ubcf4\uac00 {def}\uc758 \uac00\ub4dc\ub97c \uc5f4\uc5b4\uc816\ud78c\ub2e4.","{at}\uc758 \ub2c8\ud0a5\uc774 {def}\uc758 \uc5bc\uad74\uc5d0 \ubc15\ud78c\ub2e4. \ubb34\uc2dc\ubb34\uc2dc\ud558\ub2e4.","{at}\uc758 \ud2f0\ud504\uac00 {def}\uc758 \uc804\uc9c4\uc744 \ub04a\uc5b4\ubc84\ub9b0\ub2e4.","{at}\uc758 \ud68c\uc804 \ubc1c\ucc28\uae30\uac00 {def}\uc758 \uce21\ub450\ubd80\ub97c \uac15\ud0c0\ud55c\ub2e4."],t.s)
A.lM=s(["{at} \u0432\u043e\u043d\u0437\u0430\u0435\u0442 \u0434\u0436\u0435\u0431 \u0432 \u043f\u043e\u0434\u0431\u043e\u0440\u043e\u0434\u043e\u043a {def}. \u0420\u0435\u0437\u043a\u043e, \u0442\u043e\u0447\u043d\u043e, \u0447\u0438\u0441\u0442\u043e.","{at} \u043f\u0440\u043e\u0432\u043e\u0434\u0438\u0442 \u0430\u043f\u043f\u0435\u0440\u043a\u043e\u0442, \u043f\u043e\u0434\u0431\u0440\u0430\u0441\u044b\u0432\u0430\u044e\u0449\u0438\u0439 \u043f\u043e\u0434\u0431\u043e\u0440\u043e\u0434\u043e\u043a {def}. \u0425\u043e\u0440\u043e\u0448\u0438\u0439 \u0443\u0434\u0430\u0440.","{at} \u043d\u0435\u043e\u0436\u0438\u0434\u0430\u043d\u043d\u043e \u0431\u044c\u0451\u0442 \u0441 \u0440\u0430\u0437\u043c\u0430\u0445\u0430 \u0432 \u0432\u0438\u0441\u043e\u043a. {def} \u044d\u0442\u043e \u043f\u043e\u0447\u0443\u0432\u0441\u0442\u0432\u043e\u0432\u0430\u043b.","{at} \u043f\u0440\u043e\u0431\u0438\u0432\u0430\u0435\u0442 \u043f\u0440\u044f\u043c\u043e\u0439, {def} \u043e\u0442\u0441\u0442\u0443\u043f\u0430\u0435\u0442 \u043d\u0430 \u0434\u0432\u0430 \u0448\u0430\u0433\u0430.","{at} \u0434\u043e\u0441\u0442\u0430\u0451\u0442 \u043b\u043e\u043a\u0442\u0435\u043c \u0432 \u043f\u0440\u044b\u0436\u043a\u0435 \u0438 \u0432\u0441\u043a\u0440\u044b\u0432\u0430\u0435\u0442 \u0437\u0430\u0449\u0438\u0442\u0443 {def}.","{at} \u0432\u043e\u043d\u0437\u0430\u0435\u0442 \u043a\u043e\u043b\u0435\u043d\u043e \u0432 \u043b\u0438\u0446\u043e {def}. \u0417\u0432\u0435\u0440\u0441\u043a\u0438\u0439 \u0443\u0434\u0430\u0440.","{at} \u0432\u044b\u0441\u0442\u0440\u0435\u043b\u0438\u0432\u0430\u0435\u0442 \u0442\u0438\u043f, \u043e\u0441\u0442\u0430\u043d\u0430\u0432\u043b\u0438\u0432\u0430\u044f {def} \u043d\u0430 \u043c\u0435\u0441\u0442\u0435.","{at} \u0431\u044c\u0451\u0442 \u0441 \u0440\u0430\u0437\u0432\u043e\u0440\u043e\u0442\u0430 \u0432 \u0432\u0438\u0441\u043e\u043a {def}."],t.s)
A.lR=new B.t(A.aw,[A.dk,A.kf,A.dr,A.ct,A.fD,A.hd,A.jP,A.lM],t.M)
A.fK=s(["{at} clava gancho al h\xedgado. {def} baja el codo por instinto.","{at} mete rodilla al plexo y a {def} se le corta el aire.","{at} castiga las costillas de {def} con patada baja de l\xe1tigo.","{at} hunde el pu\xf1o en el est\xf3mago de {def}. Se dobla un instante.","{at} hunde la patada frontal en el est\xf3mago de {def}. Se le escapa el aire.","{at} cambia de nivel y mete un cruzado al plexo de {def}.","{at} castiga el costado con una patada media. Suena como un tambor.","{at} dobla el gancho: uno al cuerpo y otro al mismo sitio. {def} baja los brazos.","{at} clava un uppercut al est\xf3mago en la distancia corta.","{at} lanza la patada giratoria al h\xedgado. {def} la frena con el codo, pero la siente.","{at} trabaja el cuerpo con paciencia. Cada golpe le resta un poco de aire a {def}.","{at} responde al jab de {def} con un gancho al h\xedgado. Cambio de cara inmediato."],t.s)
A.kN=s(["{at} digs a hook into the liver. {def} drops his elbow on instinct.","{at} spears a knee into the solar plexus and {def} loses his air.","{at} whips a kick into {def}'s ribs. That one echoed.","{at} buries a fist in {def}'s gut. He folds for a second.","{at} sinks a front kick into {def}'s stomach. The air rushes out of him.","{at} changes levels and drives a cross into {def}'s solar plexus.","{at} punishes the ribs with a body kick. It sounds like a drum.","{at} doubles up the hook: one to the body and another in the same spot. {def} drops his arms.","{at} digs an uppercut into the stomach at close range.","{at} throws a spinning kick to the liver. {def} blocks it with his elbow, but he feels it.","{at} works the body patiently. Every shot takes a little more air from {def}.","{at} answers {def}'s jab with a hook to the liver. His face changes instantly."],t.s)
A.it=s(["{at} plante un crochet au foie. {def} baisse le coude par r\xe9flexe.","{at} envoie un genou au plexus et {def} perd son souffle.","{at} fouette les c\xf4tes de {def}. Le bruit claque.","{at} enfonce le poing dans le ventre de {def}. Il se plie une seconde."],t.s)
A.dJ=s(["{at} gr\xe4bt einen Haken in die Leber. {def} zieht reflexartig den Ellbogen runter.","{at} rammt ein Knie in den Solarplexus, {def} bleibt die Luft weg.","{at} peitscht einen Tritt in {def}s Rippen. Das hallte nach.","{at} vergr\xe4bt die Faust in {def}s Magen. Er knickt kurz ein."],t.s)
A.cI=s(["{at} crava um gancho no f\xedgado. {def} baixa o cotovelo por instinto.","{at} mete um joelho no plexo e {def} perde o ar.","{at} chicoteia as costelas de {def}. O som ecoa.","{at} afunda o punho no est\xf4mago de {def}. Ele dobra por um instante.","{at} afunda um chute frontal no est\xf4mago de {def}. O ar escapa.","{at} muda de n\xedvel e mete um direto no plexo de {def}.","{at} castiga a costela com um chute m\xe9dio. Soa como um tambor.","{at} dobra o gancho: um no corpo e outro no mesmo lugar. {def} abaixa os bra\xe7os.","{at} crava um uppercut no est\xf4mago na curta dist\xe2ncia.","{at} solta um chute girat\xf3rio no f\xedgado. {def} segura com o cotovelo, mas sente.","{at} trabalha o corpo com paci\xeancia. Cada golpe tira um pouco mais de ar de {def}.","{at} responde ao jab de {def} com um gancho no f\xedgado. A cara dele muda na hora."],t.s)
A.jB=s(["{at} \u306e\u30ec\u30d0\u30fc\u30d6\u30ed\u30fc\u304c\u7a81\u304d\u523a\u3055\u308b\u3002{def} \u306f\u53cd\u5c04\u7684\u306b\u8098\u3092\u4e0b\u3052\u305f\u3002","{at} \u306e\u819d\u304c\u307f\u305e\u304a\u3061\u306b\u5165\u308a\u3001{def} \u306e\u606f\u304c\u6b62\u307e\u308b\u3002","{at} \u306e\u30ed\u30fc\u30ad\u30c3\u30af\u304c {def} \u306e\u808b\u9aa8\u3092\u6253\u3064\u3002\u97f3\u304c\u97ff\u3044\u305f\u3002","{at} \u306e\u62f3\u304c {def} \u306e\u8179\u306b\u3081\u308a\u8fbc\u3080\u3002\u4e00\u77ac\u3001\u4f53\u304c\u6298\u308c\u305f\u3002"],t.s)
A.ko=s(["{at}\uc758 \ud6c5\uc774 \uac04\uc744 \ud30c\uace0\ub4e0\ub2e4. {def}\uc774 \ubcf8\ub2a5\uc801\uc73c\ub85c \ud314\uafc8\uce58\ub97c \ub0b4\ub9b0\ub2e4.","{at}\uc758 \ub2c8\ud0a5\uc774 \uba85\uce58\uc5d0 \uaf42\ud788\uace0 {def}\uc758 \uc228\uc774 \ub9c9\ud78c\ub2e4.","{at}\uc758 \ub85c\uc6b0\ud0a5\uc774 {def}\uc758 \uac08\ube44\ubf08\ub97c \ud6c4\ub824\uce5c\ub2e4. \uc18c\ub9ac\uac00 \uc6b8\ub9b0\ub2e4.","{at}\uc758 \uc8fc\uba39\uc774 {def}\uc758 \ubcf5\ubd80\uc5d0 \ubc15\ud78c\ub2e4. \uc21c\uac04 \ubab8\uc774 \uc811\ud78c\ub2e4."],t.s)
A.hx=s(["{at} \u0432\u0431\u0438\u0432\u0430\u0435\u0442 \u0445\u0443\u043a \u043f\u043e \u043f\u0435\u0447\u0435\u043d\u0438. {def} \u0440\u0435\u0444\u043b\u0435\u043a\u0442\u043e\u0440\u043d\u043e \u043e\u043f\u0443\u0441\u043a\u0430\u0435\u0442 \u043b\u043e\u043a\u043e\u0442\u044c.","{at} \u0432\u043e\u043d\u0437\u0430\u0435\u0442 \u043a\u043e\u043b\u0435\u043d\u043e \u0432 \u0441\u043e\u043b\u043d\u0435\u0447\u043d\u043e\u0435 \u0441\u043f\u043b\u0435\u0442\u0435\u043d\u0438\u0435, {def} \u0442\u0435\u0440\u044f\u0435\u0442 \u0434\u044b\u0445\u0430\u043d\u0438\u0435.","{at} \u0445\u043b\u0451\u0441\u0442\u043a\u043e \u0431\u044c\u0451\u0442 \u043f\u043e \u0440\u0451\u0431\u0440\u0430\u043c {def}. \u0417\u0432\u0443\u043a \u0440\u0430\u0437\u043d\u0451\u0441\u0441\u044f \u043f\u043e \u0437\u0430\u043b\u0443.","{at} \u0442\u043e\u043f\u0438\u0442 \u043a\u0443\u043b\u0430\u043a \u0432 \u0436\u0438\u0432\u043e\u0442\u0435 {def}. \u0422\u043e\u0442 \u043d\u0430 \u043c\u0438\u0433 \u0441\u043a\u043b\u0430\u0434\u044b\u0432\u0430\u0435\u0442\u0441\u044f."],t.s)
A.lS=new B.t(A.aw,[A.fK,A.kN,A.it,A.dJ,A.cI,A.jB,A.ko,A.hx],t.M)
A.j={es:0,en:1,pt:2}
A.je=s(["KO! {at} lands a spectacular HIGH KICK. {def} GOES OUT COLD. KNOCKOUT OF THE YEAR!","KO! {at} fakes the takedown, {def} drops his hands and eats a MONSTROUS UPPERCUT. KNOCKOUT!","KO! {at} fires an OVERHAND on the counter. {def} falls with the lights out. UNREAL!","KO! {at} buries a FLYING ELBOW into {def}'s temple. BRUTAL KNOCKOUT!","KO! Devastating combination from {at}. The last shot turns {def}'s lights off!","KO! {at} throws a spinning HEAD KICK flush on the jaw. {def} drops like a stone!","KO! FLYING KNEE from {at} straight into {def}'s face. Brutal. The ref stops it instantly!","KO! PERFECT CROSS from {at} over the guard. {def} falls face first. KNOCKOUT!","KO! {at} lands a RIGHT OVERHAND with everything behind it. {def} is down. It's over!","KO! Uppercut, hook, overhand from {at}. The last hand puts out the lights. KNOCKOUT!","KO! {at} steps off the angle and lands a PERFECT HOOK. {def} never saw it coming!","KO! ELBOW to the chin from {at}. {def} crumbles in a spiral. TECHNICAL KNOCKOUT!","KO! {at} catches {def} with a FLYING KNEE mid-takedown. SPECTACULAR!","KO! SPINNING BACK KICK from {at} to the liver. {def} folds, unable to breathe. BRUTAL!","KO! {at} lands a HIGH KICK on the jaw. {def} was out before he hit the canvas!","KO! PERFECT STRAIGHT from {at} between {def}'s hands. He drops to his knees. KNOCKOUT!","KO! {at} turns the hips over on a rear hook. PURE POWER!","KO! {at} slams {def} down on his neck. The ref waves it off without a count. TKO!","KO! {at} lands an unexpected backhand overhand. {def} was not ready. KNOCKOUT!","KO! Body work from {at} \u2014 the final uppercut seals it as {def} drops his hands!","KO! {at} fires jab, cross, HEAD KICK. The last kick silences the arena!","KO! {at} clinches up and drives an inside elbow that folds {def}. FINISHED!","KO! {at} digs an uppercut into the liver. {def} collapses forward. TKO to the body!","KO! LOOPING HOOK from {at} right on the ear. {def} loses his legs and goes down!","KO! {at} lands jab, double overhand. The second one does the damage. KNOCKOUT!","KO! {at} slips a left hook over the jab. {def} falls sideways. KNOCKOUT!","KO! {def} goes all in and {at} is waiting with the perfect counter. IT'S OVER!","KO! {at} lands a lead-leg head kick. {def} never saw it coming. KNOCKOUT!","KO! {at} chains three punches against the fence and the last one sits {def} down. KNOCKOUT!","KO! One shot: {at}'s cross lands clean and {def} falls flat on his back. HISTORIC!","KO! {at} breaks the clinch with an elbow on the way out. {def} crumples. KNOCKOUT!"],t.s)
A.fO=s(["KO! {at} acerta um HIGH KICK espetacular. {def} CAI FULMINADO. NOCAUTE DO ANO!","KO! {at} finge a queda, {def} baixa a guarda e leva um UPPERCUT INFERNAL. NOCAUTE!","KO! {at} solta um OVERHAND no contra-ataque. {def} cai com o olhar perdido. \xc9PICO!","KO! {at} crava um COTOVELO VOADOR na t\xeampora de {def}. NOCAUTE BRUTAL!","KO! Combina\xe7\xe3o devastadora de {at}. O \xfaltimo golpe apaga as luzes de {def}!","KO! {at} solta um HIGH KICK rodado no queixo. {def} desaba na lona!","KO! JOELHADA VOADORA de {at} no rosto de {def}. Brutal. O \xe1rbitro para na hora!","KO! CRUZADO PERFEITO de {at} por cima da guarda. {def} cai de cara. NOCAUTE!","KO! {at} mete um OVERHAND de direita com tudo. {def} no ch\xe3o. Acabou!","KO! Uppercut, gancho e overhand de {at}. A \xfaltima m\xe3o apaga a luz. NOCAUTE!","KO! {at} sai pelo \xe2ngulo e crava um GANCHO PERFEITO. {def} n\xe3o viu de onde veio!","KO! COTOVELADA no queixo de {at}. {def} desmorona em espiral. NOCAUTE T\xc9CNICO!","KO! {at} acerta uma JOELHADA VOADORA quando {def} entrava para a queda. ESPETACULAR!","KO! SPINNING BACK KICK de {at} no f\xedgado. {def} colapsa sem conseguir respirar. BRUTAL!","KO! {at} crava um HIGH KICK no queixo. {def} j\xe1 estava apagado antes de cair!","KO! DIRETO PERFEITO de {at} entre as m\xe3os de {def}. Cai de joelhos. NOCAUTE!","KO! {at} gira o quadril inteiro no gancho de tr\xe1s. GOLPE DE PURA POT\xcaNCIA!","KO! PROJE\xc7\xc3O de {at} e {def} cai de nuca. O \xe1rbitro para sem contar. TKO!","KO! {at} acerta um overhand invertido inesperado. {def} n\xe3o estava pronto. NOCAUTE!","KO! S\xe9rie no corpo de {at} \u2014 o \xfaltimo uppercut sela o nocaute quando {def} baixa as m\xe3os!","KO! {at} solta jab, cruzado e HIGH KICK. O chute final silencia a arena!","KO! {at} entra no clinch e mete um cotovelo por dentro que dobra {def}. ACABOU!","KO! {at} crava um uppercut no f\xedgado. {def} colapsa para a frente. TKO no corpo!","KO! GANCHO CIRCULAR de {at} direto na orelha. {def} perde o equil\xedbrio e cai!","KO! {at} acerta jab e duplo overhand. O segundo faz o estrago. NOCAUTE!","KO! {at} encaixa um gancho de esquerda por cima do jab. {def} cai de lado. NOCAUTE!","KO! {def} parte com tudo e {at} espera com o contra-ataque perfeito. ACABOU!","KO! Chute na cabe\xe7a de {at} com a perna da frente. {def} n\xe3o viu vir. NOCAUTE!","KO! {at} emenda tr\xeas socos na grade e o \xfaltimo senta {def} no ch\xe3o. NOCAUTE!","KO! Um golpe s\xf3: o direto de {at} entra limpo e {def} cai de costas. HIST\xd3RICO!","KO! {at} sai do clinch com uma cotovelada. {def} desaba. NOCAUTE!"],t.s)
A.lZ=new B.t(A.j,[A.J,A.je,A.fO],t.M)
A.c5=s(["{at} enlaza jab, cruzado y gancho al cuerpo, y remata con uppercut en la mand\xedbula de {def}.","{at} conecta un 1-2 limpio y cierra con un codo que sacude a {def}. Combinaci\xf3n perfecta.","{at} finta el derribo, {def} baja las manos y recibe un overhand de poder en la oreja.","{at} trabaja cuerpo y cabeza: hook al h\xedgado y gancho al ment\xf3n. Un cl\xe1sico.","{at} lanza una combinaci\xf3n de tres y {def} acusa el \xfaltimo golpe. Se tambalea.","{at} conecta jab, cruzado y teep, y repite la secuencia. {def} retrocede.","{at} sale de \xe1ngulo y mete el cruzado por encima de la guardia de {def}.","{at} combina patada a las costillas y sube a un high kick que roza la barbilla de {def}.","{at} dispara un 1-2-3 explosivo. El tercer golpe atraviesa la guardia de {def}.","{at} castiga el cuerpo con dos hooks y sube el uppercut al ment\xf3n. Brutal.","{at} suelta jab, cruzado, hook y uppercut en r\xe1faga. {def} solo puede cubrirse.","{at} conecta patada al muslo y, mientras {def} baja, lanza el cruzado a la cara.","{at} sale por fuera y clava un gancho en el o\xeddo de {def}. Movimiento de calidad.","{at} trabaja con \xe1ngulos: cruzado de derecha, sale a la izquierda, uppercut de izquierda.","{at} encadena codos por dentro de la guardia de {def}. Muy t\xe9cnico.","{at} lanza el 1-2 y remata con body kick mientras {def} sube la guardia. Perfecto.","{at} encadena jab, cruzado y patada giratoria al muslo. Combinaci\xf3n de manual.","{at} mete hook al h\xedgado y sube al ment\xf3n en cuanto {def} baja las manos.","{at} finta dos veces y suelta el overhand de verdad al tercer movimiento. {def} llega tarde.","{at} juega con la velocidad: jab r\xe1pido para abrir y cruzado con toda la cadera.","{at} abre con jab doble, entra con cruzado y sale con patada baja. De manual.","{at} mete gancho al cuerpo, sube a la cabeza y {def} se tapa tarde.","{at} encadena cuatro manos contra la reja. {def} sale de lado como puede.","{at} finta el jab, conecta el cruzado y castiga la pierna de apoyo de {def}.","{at} responde a la patada de {def} con un uno-dos inmediato. Le gana el intercambio."],t.s)
A.ho=s(["{at} strings together jab, cross, hook to the body and finishes with an uppercut on {def}'s jaw.","{at} lands a clean 1-2 and closes with an elbow that rattles {def}. Perfect combination.","{at} fakes the takedown, {def} drops his hands and eats a power overhand on the ear.","{at} works body and head: hook to the liver, hook to the chin. A classic.","{at} throws a three-punch combination and {def} feels the last one. He wobbles.","{at} lands jab, cross, teep, then runs it back. {def} gives ground.","{at} steps off the angle and drives the cross over {def}'s guard.","{at} mixes a kick to the ribs and goes upstairs with a head kick that grazes {def}'s chin.","{at} fires an explosive 1-2-3. The third punch splits {def}'s guard.","{at} punishes the body with two hooks and takes the uppercut upstairs. Brutal.","{at} unloads jab, cross, hook, uppercut in a burst. {def} can only cover up.","{at} lands a leg kick and, as {def} drops, throws the cross to the face.","{at} circles out and drills a hook onto {def}'s ear. Quality movement.","{at} works angles: right cross, step left, left uppercut.","{at} strings elbows together inside {def}'s guard. Very technical.","{at} throws the 1-2 and finishes with a body kick as {def} lifts his guard. Perfect.","{at} chains jab, cross, spinning kick to the thigh. Textbook MMA.","{at} digs a hook into the liver and goes upstairs the moment {def} drops his hands.","{at} feints twice and throws the real overhand on the third. {def} is late.","{at} plays with speed: quick jab to open, then the cross with everything on it.","{at} opens with a double jab, steps in with a cross and exits with a low kick. Textbook.","{at} goes hook to the body, up to the head, and {def} covers up too late.","{at} chains four punches against the fence. {def} escapes sideways however he can.","{at} feints the jab, lands the cross and punishes {def}'s lead leg.","{at} answers {def}'s kick with an instant one-two. He wins the exchange."],t.s)
A.lE=s(["{at} emenda jab, cruzado e gancho no corpo, e finaliza com um uppercut no queixo de {def}.","{at} acerta um 1-2 limpo e fecha com um cotovelo que sacode {def}. Combina\xe7\xe3o perfeita.","{at} finge a queda, {def} baixa as m\xe3os e leva um overhand de pot\xeancia na orelha.","{at} trabalha corpo e cabe\xe7a: gancho no f\xedgado e gancho no queixo. Um cl\xe1ssico.","{at} solta uma sequ\xeancia de tr\xeas e {def} sente o \xfaltimo golpe. Fica bambo.","{at} acerta jab, cruzado e teep, e repete a sequ\xeancia. {def} recua.","{at} sai pelo \xe2ngulo e mete o cruzado por cima da guarda de {def}.","{at} combina chute nas costelas e sobe num high kick que raspa o queixo de {def}.","{at} dispara um 1-2-3 explosivo. O terceiro golpe atravessa a guarda de {def}.","{at} castiga o corpo com dois ganchos e sobe o uppercut ao queixo. Brutal.","{at} solta jab, cruzado, gancho e uppercut em rajada. {def} s\xf3 consegue se cobrir.","{at} acerta um chute na coxa e, enquanto {def} baixa, solta o cruzado no rosto.","{at} circula por fora e crava um gancho na orelha de {def}. Movimento de qualidade.","{at} trabalha \xe2ngulos: cruzado de direita, sai pela esquerda, uppercut de esquerda.","{at} emenda cotoveladas por dentro da guarda de {def}. Muito t\xe9cnico.","{at} solta o 1-2 e finaliza com body kick enquanto {def} sobe a guarda. Perfeito.","{at} encadeia jab, cruzado e chute rodado na coxa. Combina\xe7\xe3o de manual.","{at} mete gancho no f\xedgado e sobe ao queixo assim que {def} baixa as m\xe3os.","{at} finge duas vezes e solta o overhand de verdade no terceiro movimento. {def} chega tarde.","{at} joga com a velocidade: jab r\xe1pido para abrir e cruzado com todo o quadril.","{at} abre com jab duplo, entra com direto e sai com chute baixo. De manual.","{at} mete gancho no corpo, sobe para a cabe\xe7a e {def} se cobre tarde.","{at} emenda quatro socos na grade. {def} sai de lado como pode.","{at} finta o jab, acerta o direto e castiga a perna de apoio de {def}.","{at} responde ao chute de {def} com um um-dois imediato. Vence a troca."],t.s)
A.m_=new B.t(A.j,[A.c5,A.ho,A.lE],t.M)
A.jD=s(["{at} conecta calf kick al gemelo de {def}. La pierna empieza a ceder.","{at} trabaja con patadas bajas repetidas. El muslo de {def} est\xe1 machacado.","{at} lanza patada de hacha a la rodilla externa de {def}. Muy peligroso.","{at} sigue atacando las piernas sin descanso. {def} cojea visiblemente.","{at} conecta patada al muslo interno que abre la guardia baja de {def}.","{at} remata con una patada al peron\xe9. La movilidad de {def} se resiente.","{at} clava una patada oblicua en la rodilla de {def}. Gesto de dolor.","{at} encadena patadas bajas. Estrategia de desgaste, calculada.","{at} conecta una patada baja de reverso \u2014 \xe1ngulo imposible de bloquear.","{at} sube el calf kick al muslo de {def}. Ya no camina igual.","{at} golpea el peron\xe9 y la pierna de {def} tiembla.","{at} combina patada baja con el jab. {def} no puede bloquear las dos.","{at} castiga el muslo de {def} con patadas de karate. Acumulativas y dolorosas.","{at} busca el tend\xf3n de Aquiles de {def} con una patada de hacha. Estrat\xe9gico.","{at} conecta patada a la cara interna del muslo. {def} muestra incomodidad.","{at} vuelve a la misma pierna. {def} ya apoya con cuidado.","{at} mete una patada baja por dentro que desequilibra a {def}.","{at} castiga el gemelo de {def} cada vez que este carga el peso delante.","{at} remata la combinaci\xf3n con patada al muslo. {def} cambia de guardia para protegerse.","{at} chequea la patada de {def} y devuelve otra m\xe1s dura."],t.s)
A.iu=s(["{at} lands a calf kick on {def}'s lead leg. It's starting to buckle.","{at} keeps hammering low kicks. {def}'s thigh is chewed up.","{at} throws an axe kick at the outside of {def}'s knee. Dangerous stuff.","{at} keeps attacking the legs without a break. {def} is visibly limping.","{at} lands an inside thigh kick that pries {def}'s low guard open.","{at} finishes with a kick to the fibula. {def}'s movement is suffering.","{at} drives an oblique kick into {def}'s knee. He winces.","{at} chains low kicks together. Calculated attrition.","{at} lands a spinning low kick \u2014 impossible angle to block.","{at} moves the calf kick up to the thigh. {def} isn't walking the same.","{at} cracks the fibula and {def}'s leg shudders.","{at} pairs the low kick with the jab. {def} can't block both.","{at} punishes {def}'s thigh with karate kicks. Cumulative and painful.","{at} goes after {def}'s Achilles with an axe kick. Strategic.","{at} lands a kick to the inner thigh. {def} shows discomfort.","{at} goes back to the same leg. {def} is already putting weight on it carefully.","{at} lands an inside low kick that knocks {def} off balance.","{at} punishes {def}'s calf every time he puts his weight forward.","{at} finishes the combination with a thigh kick. {def} switches stance to protect himself.","{at} checks {def}'s kick and returns a harder one."],t.s)
A.ej=s(["{at} acerta um calf kick na panturrilha de {def}. A perna come\xe7a a ceder.","{at} martela chutes baixos sem parar. A coxa de {def} est\xe1 destru\xedda.","{at} solta um chute machadada no joelho externo de {def}. Muito perigoso.","{at} segue atacando as pernas sem descanso. {def} manca visivelmente.","{at} acerta um chute na parte interna da coxa e abre a guarda baixa de {def}.","{at} finaliza com um chute na f\xedbula. A mobilidade de {def} sofre.","{at} crava um chute obl\xedquo no joelho de {def}. Careta de dor.","{at} encadeia chutes baixos. Desgaste calculado.","{at} acerta um chute baixo rodado \u2014 \xe2ngulo imposs\xedvel de bloquear.","{at} sobe o calf kick para a coxa de {def}. Ele j\xe1 n\xe3o anda igual.","{at} bate na f\xedbula e a perna de {def} treme.","{at} combina o chute baixo com o jab. {def} n\xe3o bloqueia os dois.","{at} castiga a coxa de {def} com chutes de karat\xea. Cumulativos e doloridos.","{at} mira o tend\xe3o de Aquiles de {def} com uma machadada. Estrat\xe9gico.","{at} acerta um chute na parte interna da coxa. {def} demonstra desconforto.","{at} volta \xe0 mesma perna. {def} j\xe1 pisa com cuidado.","{at} acerta um chute baixo por dentro que desequilibra {def}.","{at} castiga a panturrilha de {def} toda vez que ele joga o peso para a frente.","{at} fecha a combina\xe7\xe3o com chute na coxa. {def} troca a base para se proteger.","{at} bloqueia o chute de {def} e devolve outro mais forte."],t.s)
A.lT=new B.t(A.j,[A.jD,A.iu,A.ej],t.M)
A.d9=s(["{at} dispara un double leg explosivo, levanta a {def} y lo azota contra la lona.","{at} ejecuta un single leg perfecto. Carga a {def} y lo deposita en el suelo.","{at} usa un hip toss desde el clinch. {def} cae de espaldas.","{at} dispara el derribo y aplasta a {def} contra la reja con control total.","{at} engancha el tobillo y derriba a {def}. Ca\xedda limpia.","{at} cambia niveles y entra a high crotch. {def} no puede defenderse.","{at} mete un barrido de judo por dentro. {def} aterriza de lado.","{at} finta el cruzado y entra con double leg por debajo. De manual.","{at} agarra la cintura por detr\xe1s y ejecuta un suplex. {def} aterriza de nuca.","{at} presiona contra la reja y barre la pierna. {def} cae de espaldas.","{at} dispara una penetraci\xf3n explosiva. {def} no tuvo tiempo de reaccionar.","{at} usa uchi-mata y voltea a {def} sobre su cadera. Impresionante.","{at} cierra un body lock por detr\xe1s y lleva a {def} al suelo con control.","{at} amaga el jab y entra por abajo. Derribo de escuela, imposible de evitar.","{at} usa el clinch como trampa: barrido de pierna y {def} toca lona.","{at} atrapa la patada de {def} y lo barre la pierna de apoyo. Al suelo.","{at} cambia de nivel tras el jab y termina un double leg limpio contra la reja.","{at} gana el underhook, gira la cadera y proyecta a {def} con un harai goshi.","{at} insiste tres veces contra la reja y a la cuarta lleva a {def} abajo.","{at} lee la entrada de {def}, le baja la cabeza y lo tumba con un trip de pierna."],t.s)
A.fo=s(["{at} shoots an explosive double leg, lifts {def} and slams him to the mat.","{at} hits a perfect single leg. He carries {def} and puts him down.","{at} uses a hip toss from the clinch. {def} lands on his back.","{at} shoots the takedown and pins {def} against the fence with total control.","{at} hooks the ankle and trips {def} down. Clean finish.","{at} changes levels into a high crotch. {def} has no answer.","{at} lands an inside judo sweep. {def} lands on his side.","{at} feints the cross and dives under with a double leg. Textbook.","{at} locks the waist from behind and hits a suplex. {def} lands on his neck.","{at} presses him on the fence and sweeps the leg. {def} goes down on his back.","{at} shoots an explosive penetration step. {def} had no time to react.","{at} hits an uchi-mata and flips {def} over his hip. Stunning.","{at} closes a rear body lock and takes {def} down with control.","{at} shows the jab and goes underneath. Textbook takedown, nothing to be done.","{at} uses the clinch as a trap: leg sweep and {def} hits the canvas.","{at} catches {def}'s kick and sweeps the standing leg. Down he goes.","{at} changes levels behind the jab and finishes a clean double leg against the fence.","{at} wins the underhook, turns his hips and throws {def} with a harai goshi.","{at} keeps at it three times against the fence and on the fourth gets {def} down.","{at} reads {def}'s entry, pulls his head down and drops him with a leg trip."],t.s)
A.j4=s(["{at} entra num double leg explosivo, levanta {def} e o joga na lona.","{at} aplica um single leg perfeito. Carrega {def} e o coloca no ch\xe3o.","{at} usa um hip toss do clinch. {def} cai de costas.","{at} entra na queda e prensa {def} contra a grade com controle total.","{at} engancha o tornozelo e derruba {def}. Queda limpa.","{at} muda de n\xedvel e entra de high crotch. {def} n\xe3o tem resposta.","{at} aplica um varrimento de jud\xf4 por dentro. {def} cai de lado.","{at} finge o cruzado e entra por baixo num double leg. De manual.","{at} agarra a cintura por tr\xe1s e aplica um suplex. {def} cai de nuca.","{at} prensa na grade e varre a perna. {def} cai de costas.","{at} dispara uma entrada explosiva. {def} n\xe3o teve tempo de reagir.","{at} aplica um uchi-mata e vira {def} sobre o quadril. Impressionante.","{at} fecha um body lock por tr\xe1s e leva {def} ao ch\xe3o com controle.","{at} mostra o jab e entra por baixo. Queda de escola, imposs\xedvel de evitar.","{at} usa o clinch como armadilha: varrimento e {def} toca a lona.","{at} segura o chute de {def} e varre a perna de apoio. Para o ch\xe3o.","{at} muda de n\xedvel atr\xe1s do jab e completa um double leg limpo na grade.","{at} ganha o underhook, gira o quadril e projeta {def} com um harai goshi.","{at} insiste tr\xeas vezes na grade e na quarta leva {def} para baixo.","{at} l\xea a entrada de {def}, abaixa a cabe\xe7a dele e o derruba com uma rasteira."],t.s)
A.lX=new B.t(A.j,[A.d9,A.fo,A.j4],t.M)
A.lh=s(["MONTADA COMPLETA: {at} posturiza y deja caer codos que parten la frente de {def}.","{at} en montada: martillazos combinados con codos. {def} solo se cubre.","{at} se incorpora en la montada y deja caer el pu\xf1o de poder. Devastador.","{at} posturiza desde la montada y conecta overhand tras overhand. Sin piedad.","Montada alta de {at}. Codos diagonales que abren el cuero cabelludo de {def}.","{at} castiga las costillas de {def} con pu\xf1os de martillo desde arriba.","{at} amaga la sumisi\xf3n y, cuando {def} defiende, clava el codo al ment\xf3n.","{at} en montada alta: pu\xf1os en cascada sobre la guardia de {def}.","{at} lanza un codo de doce a seis a la frente. El \xe1rbitro se acerca a mirar.","Martillazos de {at} desde la montada. {def} se cubre, pero el da\xf1o se acumula.","{at} posturiza y suelta la derecha al lateral de la cabeza de {def}.","{at} conecta un codo lateral y empieza a correr la sangre. Situaci\xf3n cr\xedtica.","{at} sube a la montada alta y deja caer martillazos. {def} gira buscando aire.","{at} aprieta las rodillas en la montada. {def} intenta el puente y no lo consigue.","{at} amaga el brazo y castiga con codos cortos desde arriba.","Desde la montada, {at} busca el \xe1ngulo para soltar las manos. {def} se tapa como puede.","{at} recupera la montada tras el intento de escape de {def}. Paciencia de grappler."],t.s)
A.iv=s(["FULL MOUNT: {at} postures up and drops elbows that split {def}'s forehead.","{at} in mount: hammerfists mixed with elbows. {def} can only cover.","{at} sits up in the mount and drops the power hand. Devastating.","{at} postures from mount and lands overhand after overhand. No mercy.","High mount from {at}. Diagonal elbows opening {def}'s scalp.","{at} punishes {def}'s ribs with hammerfists from the top.","{at} threatens the submission and, as {def} defends, drills an elbow to the chin.","{at} in high mount \u2014 punches raining down on {def}'s guard.","{at} throws a twelve-to-six elbow onto the forehead. The ref moves in for a look.","Hammerfists from {at} in mount. {def} covers, but the damage piles up.","{at} postures and lands the right hand on the side of {def}'s head.","{at} lands a side elbow and the blood starts running. Critical spot.","{at} climbs to high mount and drops hammerfists. {def} turns looking for air.","{at} squeezes his knees in the mount. {def} tries to bridge and can't.","{at} threatens the arm and punishes with short elbows from on top.","From mount, {at} looks for the angle to let his hands go. {def} covers up however he can.","{at} regains the mount after {def}'s escape attempt. A grappler's patience."],t.s)
A.lG=s(["MONTADA COMPLETA: {at} se levanta e desce cotoveladas que abrem a testa de {def}.","{at} na montada: marteladas misturadas com cotoveladas. {def} s\xf3 se cobre.","{at} se ergue na montada e desce a m\xe3o de pot\xeancia. Devastador.","{at} se posiciona na montada e acerta overhand atr\xe1s de overhand. Sem piedade.","Montada alta de {at}. Cotoveladas diagonais que abrem o couro cabeludo de {def}.","{at} castiga as costelas de {def} com marteladas de cima.","{at} amea\xe7a a finaliza\xe7\xe3o e, quando {def} defende, crava o cotovelo no queixo.","{at} em montada alta \u2014 socos em cascata sobre a guarda de {def}.","{at} solta um cotovelo de doze \xe0s seis na testa. O \xe1rbitro se aproxima para ver.","Marteladas de {at} da montada. {def} se cobre, mas o dano acumula.","{at} se posiciona e acerta a direita na lateral da cabe\xe7a de {def}.","{at} acerta um cotovelo lateral e o sangue come\xe7a a escorrer. Situa\xe7\xe3o cr\xedtica.","{at} sobe para a montada alta e solta marteladas. {def} gira procurando ar.","{at} aperta os joelhos na montada. {def} tenta a ponte e n\xe3o consegue.","{at} amea\xe7a o bra\xe7o e castiga com cotoveladas curtas por cima.","Da montada, {at} busca o \xe2ngulo para soltar as m\xe3os. {def} se cobre como pode.","{at} recupera a montada depois da tentativa de fuga de {def}. Paci\xeancia de grappler."],t.s)
A.m2=new B.t(A.j,[A.lh,A.iv,A.lG],t.M)
A.fa=s(["ESPALDA TOMADA: {at} castiga el rostro de {def} desde el costado. Sin escapatoria.","{at} mantiene los ganchos y golpea el lateral del cr\xe1neo de {def}.","{at} con ganchos profundos: martillazos al lado de la cabeza de {def}.","{at} controla con body lock y castiga con pu\xf1os al costado de {def}.","{at} alterna golpes al cuerpo y a la cabeza desde la espalda. Ag\xf3nico.","{at} libera un gancho y clava un codo en el p\xf3mulo de {def}. \xc1ngulo brutal.","{at} usa la reja para mantener la posici\xf3n y mete pu\xf1os al o\xeddo de {def}.","Dominio absoluto de {at} desde la espalda. {def} no tiene respuesta.","{at} cruza el cuerpo en tri\xe1ngulo por la espalda. {def} no puede girarse.","{at} pelea la mano de {def} para meter el brazo bajo la barbilla.","{at} suelta golpes cortos desde la espalda mientras {def} se defiende el cuello.","{at} vuelve a los ganchos tras el intento de {def} de sacud\xedrselo.","{at} pasa de la espalda a la montada cuando {def} gira demasiado. Lectura perfecta.","{at} controla las mu\xf1ecas de {def} y aprieta. Cada minuto ah\xed pesa en las tarjetas."],t.s)
A.f_=s(["BACK TAKEN: {at} punishes {def}'s face from the side. No way out.","{at} keeps the hooks in and cracks the side of {def}'s skull.","{at} with both hooks deep \u2014 hammerfists to the side of {def}'s head.","{at} controls with a body lock and digs punches into {def}'s ribs.","{at} alternates body and head from the back. Agonising.","{at} frees a hook and drives an elbow into {def}'s cheekbone. Brutal angle.","{at} uses the fence to hold position and lands punches on {def}'s ear.","Total dominance from {at} on the back. {def} has no answer.","{at} locks a body triangle from the back. {def} can't turn around.","{at} fights {def}'s hand to slip his arm under the chin.","{at} throws short shots from the back while {def} defends his neck.","{at} gets his hooks back in after {def} tries to shake him off.","{at} moves from the back to mount when {def} turns too far. Perfect read.","{at} controls {def}'s wrists and squeezes. Every minute there counts on the cards."],t.s)
A.ka=s(["COSTAS TOMADAS: {at} castiga o rosto de {def} pela lateral. Sem sa\xedda.","{at} mant\xe9m os ganchos e bate na lateral do cr\xe2nio de {def}.","{at} com os ganchos fundos \u2014 marteladas na lateral da cabe\xe7a de {def}.","{at} controla com body lock e enfia socos nas costelas de {def}.","{at} alterna corpo e cabe\xe7a pelas costas. Agonizante.","{at} solta um gancho e crava um cotovelo na ma\xe7\xe3 do rosto de {def}. \xc2ngulo brutal.","{at} usa a grade para manter a posi\xe7\xe3o e acerta socos na orelha de {def}.","Dom\xednio absoluto de {at} pelas costas. {def} n\xe3o tem resposta.","{at} fecha o tri\xe2ngulo de corpo pelas costas. {def} n\xe3o consegue girar.","{at} briga com a m\xe3o de {def} para passar o bra\xe7o por baixo do queixo.","{at} solta golpes curtos pelas costas enquanto {def} defende o pesco\xe7o.","{at} recoloca os ganchos depois que {def} tenta se livrar dele.","{at} passa das costas para a montada quando {def} gira demais. Leitura perfeita.","{at} controla os punhos de {def} e aperta. Cada minuto ali pesa nas papeletas."],t.s)
A.m3=new B.t(A.j,[A.fa,A.f_,A.ka],t.M)
A.bK=s(["{at} castiga desde la guardia con martillazos y codos cortos.","{at} trabaja codos desde media guardia. {def} intenta atrapar un brazo.","{at} suelta pu\xf1os mientras {def} busca el \xe1ngulo para levantarse.","{at} pasa el peso y clava codos al h\xedgado de {def} desde la guardia.","{at} amaga la pasada y, cuando {def} reacciona, mete el codo.","{at} sube rodillas al cuerpo de {def} desde la guardia cerrada.","{at} usa el peso para mantener a {def} plano y castiga las costillas.","{at} pasa la media guardia y conecta un martillazo antes de que {def} recupere.","{at} clava un codo de doce a seis en el centro del rostro de {def}.","{at} trabaja con pu\xf1os cortos al cuerpo. Da\xf1o acumulado que seca el cardio.","{at} pasa a media guardia y aplasta a {def} con el hombro en la cara.","{def} atrapa la cabeza de {at} desde abajo y evita el golpe. Pelea de posiciones.","{at} se pone de pie dentro de la guardia y castiga las piernas de {def}.","{def} busca un tri\xe1ngulo desde abajo. {at} posturiza a tiempo y sale.","{at} controla las caderas de {def} y suelta codos cortos. Trabajo lento pero eficaz.","{def} levanta la cadera y casi barre a {at}, que vuelve a asentarse arriba."],t.s)
A.ky=s(["{at} works from inside the guard with hammerfists and short elbows.","{at} lands elbows from half guard. {def} tries to trap an arm.","{at} throws punches while {def} looks for the angle to stand up.","{at} shifts his weight and digs elbows into {def}'s liver from the guard.","{at} fakes the pass and, as {def} reacts, buries the elbow.","{at} drives knees into {def}'s body from closed guard.","{at} uses his weight to keep {def} flat and hammers the ribs.","{at} passes half guard and lands a hammerfist before {def} can recover.","{at} spikes a twelve-to-six elbow into the middle of {def}'s face.","{at} works short punches to the body. Cumulative damage that drains the gas tank.","{at} passes to half guard and smothers {def} with his shoulder on the face.","{def} ties up {at}'s head from the bottom and avoids the punch. A battle of positions.","{at} stands up inside the guard and punishes {def}'s legs.","{def} hunts a triangle from the bottom. {at} postures up in time and escapes.","{at} controls {def}'s hips and drops short elbows. Slow but effective work.","{def} lifts his hips and nearly sweeps {at}, who settles back on top."],t.s)
A.kT=s(["{at} castiga de dentro da guarda com marteladas e cotoveladas curtas.","{at} acerta cotoveladas da meia-guarda. {def} tenta prender um bra\xe7o.","{at} solta socos enquanto {def} procura o \xe2ngulo para levantar.","{at} desloca o peso e crava cotoveladas no f\xedgado de {def} desde a guarda.","{at} finge a passagem e, quando {def} reage, enfia o cotovelo.","{at} sobe joelhadas no corpo de {def} da guarda fechada.","{at} usa o peso para manter {def} esticado e martela as costelas.","{at} passa a meia-guarda e acerta uma martelada antes de {def} recuperar.","{at} crava um cotovelo de doze \xe0s seis no meio do rosto de {def}.","{at} trabalha socos curtos no corpo. Dano acumulado que seca o cardio.","{at} passa para a meia-guarda e esmaga {def} com o ombro no rosto.","{def} prende a cabe\xe7a de {at} por baixo e evita o golpe. Briga de posi\xe7\xf5es.","{at} se levanta dentro da guarda e castiga as pernas de {def}.","{def} busca um tri\xe2ngulo por baixo. {at} se posiciona a tempo e sai.","{at} controla o quadril de {def} e solta cotoveladas curtas. Trabalho lento, mas eficaz.","{def} levanta o quadril e quase raspa {at}, que volta a se firmar por cima."],t.s)
A.m0=new B.t(A.j,[A.bK,A.ky,A.kT],t.M)
A.fp=s(["La arena explota. Nadie puede creer lo que acaba de pasar.","El p\xfablico enloquece: esto ya es pelea del a\xf1o.","C\xe1nticos en las gradas. La noche ya es hist\xf3rica.","Los fans se ponen de pie. De esas noches que no se olvidan.","Rugido ensordecedor. Esto es MMA puro.","La arena entera grita al un\xedsono. Momento \xe9pico.","Los fot\xf3grafos se abalanzan hacia la jaula. Algo grande est\xe1 pasando.","Ovaci\xf3n cerrada. Los dos peleadores se han ganado este respeto.","Hasta el \xe1rbitro sonr\xede. \xa1Qu\xe9 pelea tan brutal!","El suelo tiembla con los gritos. Atm\xf3sfera \xfanica.","De esas noches que explican por qu\xe9 se ama este deporte.","El comentarista se queda sin voz. Las im\xe1genes hablan solas.","Miles de personas de pie. El recinto vibra.","El p\xfablico corea el nombre del peleador. Momento irrepetible.","Ambiente el\xe9ctrico. La tensi\xf3n en la jaula se puede tocar.","Silencio total y despu\xe9s el estruendo. El estadio explota.","Todo el pabell\xf3n en pie. Nadie se ha vuelto a sentar.","El rugido del p\xfablico tapa hasta la voz de los comentaristas.","Las gradas corean el nombre del que va por delante.","Se oyen palmas en cada intercambio. Esto es lo que vino a ver la gente."],t.s)
A.jo=s(["The arena erupts. Nobody can believe what just happened.","The crowd goes wild \u2014 this is already fight of the year.","Chants in the stands. This night is already history.","Fans are on their feet. One of those nights you never forget.","A deafening roar. This is MMA at its purest.","The whole arena shouts as one. Epic moment.","Photographers surge toward the cage. Something big is happening.","A standing ovation. Both fighters have earned this respect.","Even the referee is smiling. What a brutal fight!","The floor shakes with the noise. Unique atmosphere.","One of those nights that explains why people love this sport.","The commentator loses his voice. The pictures speak for themselves.","Thousands on their feet. The building is shaking.","The crowd chants the fighter's name. A moment you can't repeat.","Electric atmosphere. You could touch the tension in the cage.","Dead silence, then thunder. The arena explodes.","The whole arena is on its feet. Nobody has sat back down.","The roar of the crowd drowns out even the commentators.","The stands chant the name of the man in front.","Applause at every exchange. This is what people came to see."],t.s)
A.eA=s(["A arena explode. Ningu\xe9m acredita no que acabou de acontecer.","O p\xfablico enlouquece \u2014 isso j\xe1 \xe9 luta do ano.","C\xe2nticos nas arquibancadas. A noite j\xe1 \xe9 hist\xf3rica.","Os f\xe3s se levantam. Daquelas noites que n\xe3o se esquecem.","Rugido ensurdecedor. Isso \xe9 MMA puro.","A arena inteira grita em un\xedssono. Momento \xe9pico.","Os fot\xf3grafos avan\xe7am para o cage. Algo grande est\xe1 acontecendo.","Ova\xe7\xe3o de p\xe9. Os dois lutadores merecem esse respeito.","At\xe9 o \xe1rbitro sorri. Que luta brutal!","O ch\xe3o treme com os gritos. Atmosfera \xfanica.","Daquelas noites que explicam por que se ama este esporte.","O comentarista fica sem voz. As imagens falam por si.","Milhares de pessoas de p\xe9. O gin\xe1sio vibra.","O p\xfablico grita o nome do lutador. Momento irrepet\xedvel.","Clima el\xe9trico. D\xe1 para tocar a tens\xe3o dentro do cage.","Sil\xeancio total e depois o estrondo. A arena explode.","O gin\xe1sio inteiro de p\xe9. Ningu\xe9m voltou a se sentar.","O rugido do p\xfablico abafa at\xe9 a voz dos narradores.","A arquibancada grita o nome de quem est\xe1 na frente.","Aplausos a cada troca. \xc9 isso que o pessoal veio ver."],t.s)
A.lW=new B.t(A.j,[A.fp,A.jo,A.eA],t.M)
A.cF=s(["El p\xfablico abuchea. Piden m\xe1s acci\xf3n dentro de la jaula.","Silbidos en las gradas. La gente quiere pelea, no control.","El respetable exige acci\xf3n. Han pagado por ver un combate.","Pitidos generalizados. El ambiente se tensa en las gradas.",'Un sector grita "\xa1pelea, pelea!". El \xe1rbitro lo nota.',"La paciencia del p\xfablico se agota. Necesitan intercambios.","Insatisfacci\xf3n en las gradas. Esto no es lo que esperaban.","Abucheos que van a m\xe1s. La pelea necesita subir el ritmo ya.","El suelo retumba con los pitidos. Mensaje claro para los dos.","La producci\xf3n sube el volumen de la m\xfasica. Muy mala se\xf1al.","Pitada general. El p\xfablico pide que se suelten las manos.",'Alguien grita desde la grada: "\xa1Esto no es lucha libre!". Risas y silbidos.',"El p\xfablico se impacienta. Dan palmas lentas, de las que piden acci\xf3n.","Murmullo de decepci\xf3n. Esperaban fuegos artificiales.","Las gradas se vac\xedan camino de la barra. Mala se\xf1al para los dos.","Abucheos. La gente quiere ver golpes, no abrazos contra la reja."],t.s)
A.hc=s(["The crowd boos. They want more action in the cage.","Whistles in the stands. People came for a fight, not for control.","The paying public demands action. They came to see a scrap.","Widespread jeering. The mood in the stands is turning.",'A section starts chanting "fight, fight!". The ref notices.',"The crowd is running out of patience. They need exchanges.","Discontent in the stands. This isn't what they came for.","The booing is growing. This fight needs a change of pace, now.","The floor rumbles with jeers. Clear message for both men.","Production turns the music up. That's a very bad sign.","Whistles all around. The crowd wants them to let their hands go.",'Someone yells from the stands: "This isn\'t wrestling!". Laughter and whistles.',"The crowd is getting impatient. A slow handclap, the kind that demands action.","A murmur of disappointment. They were expecting fireworks.","The stands empty towards the bar. A bad sign for both of them.","Boos. People want to see punches, not hugs against the fence."],t.s)
A.c7=s(["O p\xfablico vaia. Quer mais a\xe7\xe3o dentro do cage.","Assobios nas arquibancadas. A galera quer luta, n\xe3o controle.","O p\xfablico exige a\xe7\xe3o. Pagou para ver um combate.","Vaias generalizadas. O clima nas arquibancadas azeda.",'Um setor come\xe7a a gritar "luta, luta!". O \xe1rbitro percebe.',"A paci\xeancia do p\xfablico acaba. Precisam de troca\xe7\xe3o.","Insatisfa\xe7\xe3o nas arquibancadas. N\xe3o \xe9 isso que vieram ver.","As vaias aumentam. A luta precisa mudar de ritmo, e j\xe1.","O ch\xe3o retumba com as vaias. Recado claro para os dois.","A produ\xe7\xe3o sobe o volume da m\xfasica. P\xe9ssimo sinal.","Vaia geral. O p\xfablico pede que soltem as m\xe3os.",'Algu\xe9m grita da arquibancada: "Isso n\xe3o \xe9 luta livre!". Risadas e vaias.',"O p\xfablico se impacienta. Palmas lentas, das que pedem a\xe7\xe3o.","Murm\xfario de decep\xe7\xe3o. Esperavam fogos de artif\xedcio.","A arquibancada esvazia rumo ao bar. Mau sinal para os dois.","Vaias. O pessoal quer ver golpes, n\xe3o abra\xe7os na grade."],t.s)
A.lV=new B.t(A.j,[A.cF,A.hc,A.c7],t.M)
A.hf=s(['El \xe1rbitro grita: "\xa1Trabajen, trabajen!". Advertencia oficial.','El \xe1rbitro interviene: "\xa1Cuidado con los golpes bajos!".',"El \xe1rbitro pide acci\xf3n o los separar\xe1. Cuenta atr\xe1s.",'Advertencia del \xe1rbitro: "\xa1Activos, activos!". Sin respiro.',"El \xe1rbitro se interpone y empuja a los dos al centro.",'El \xe1rbitro ordena: "\xa1Mejoren posici\xf3n o los levanto!".',"Pausa t\xe9cnica. El \xe1rbitro revisa el estado de los dos.","El \xe1rbitro avisa: sin acci\xf3n en diez segundos, de pie.",'El tercer hombre interviene: "\xa1Quiero acci\xf3n inmediata!".',"El \xe1rbitro levanta la mano: \xfaltima advertencia antes del punto.",'El \xe1rbitro corta: "\xa1Esto es una pelea, no una siesta!".','El \xe1rbitro separa a los dos: "\xa1Manos abiertas fuera!". Aviso por los dedos.','El \xe1rbitro avisa: "\xa1Suelta la reja!". A la pr\xf3xima, punto.','El \xe1rbitro se mete entre los dos: "\xa1Nada de cabezazos!".','El \xe1rbitro para la acci\xf3n y se\xf1ala la nuca: "\xa1Ah\xed no se pega!".','El \xe1rbitro pierde la paciencia: "\xa1Trabajad o os levanto!".'],t.s)
A.h7=s(['The referee shouts: "Work, work!" Official warning.','The referee steps in: "Watch the low blows!"',"The referee asks for action or he'll break them. Counting down.",'Warning from the referee: "Stay active!" No let-up.',"The referee steps between them and pushes both to the centre.",'The referee orders: "Improve position or I stand you up!"',"Technical pause. The referee checks on both fighters.","The referee gives notice: no action in ten seconds and they're up.",'The third man in the cage steps in: "I want action right now!"',"The referee raises a hand \u2014 final warning before a point.",'The referee cuts in: "This is a fight, not a nap!"','The referee separates them: "Keep those open hands away!". A warning for the fingers.','The referee warns: "Let go of the fence!". Next time, a point.','The referee steps between them: "No headbutts!".','The referee stops the action and points at the back of the head: "You don\'t hit there!".','The referee loses patience: "Work or I stand you up!".'],t.s)
A.j6=s(['O \xe1rbitro grita: "Trabalhem, trabalhem!". Advert\xeancia oficial.','O \xe1rbitro interv\xe9m: "Cuidado com os golpes baixos!".',"O \xe1rbitro pede a\xe7\xe3o ou vai separar. Contagem regressiva.",'Advert\xeancia do \xe1rbitro: "Ativos, ativos!". Sem tr\xe9gua.',"O \xe1rbitro se mete no meio e empurra os dois para o centro.",'O \xe1rbitro ordena: "Melhorem a posi\xe7\xe3o ou eu levanto voc\xeas!".',"Pausa t\xe9cnica. O \xe1rbitro checa o estado dos dois.","O \xe1rbitro avisa: sem a\xe7\xe3o em dez segundos, ficam de p\xe9.",'O terceiro homem no cage interv\xe9m: "Quero a\xe7\xe3o agora!".',"O \xe1rbitro levanta a m\xe3o \u2014 \xfaltima advert\xeancia antes do ponto.",'O \xe1rbitro corta: "Isto \xe9 uma luta, n\xe3o uma soneca!".','O \xe1rbitro separa os dois: "Nada de m\xe3o aberta!". Aviso pelos dedos.','O \xe1rbitro avisa: "Solta a grade!". Na pr\xf3xima, ponto.','O \xe1rbitro entra entre os dois: "Nada de cabe\xe7ada!".','O \xe1rbitro para a a\xe7\xe3o e aponta a nuca: "A\xed n\xe3o se bate!".','O \xe1rbitro perde a paci\xeancia: "Trabalhem ou eu levanto voc\xeas!".'],t.s)
A.lY=new B.t(A.j,[A.hf,A.h7,A.j6],t.M)
A.kz=s(["{at} agarra la nuca de {def} y clava rodillazos al est\xf3mago.","{at} trabaja el boxeo sucio: uppercuts y codos cortos por dentro.","{at} usa el over-under y castiga con rodillas repetidas al cuerpo.","{at} cierra el doble collar y clava un rodillazo en el pecho de {def}.","{at} controla la cabeza y deja caer codos sobre el cuero cabelludo de {def}.","{at} trabaja el cuerpo en el clinch con hooks que no dan respiro.","{at} golpea la costilla flotante de {def} con la rodilla desde el plum.","{at} sube la rodilla al plexo de {def}. El aire se le va de golpe.","{at} mete un codo lateral que hace sangrar a {def}. Control total.","{at} usa el clinch de muay thai y martillea el muslo con rodillas.","{at} amarra la cabeza con las dos manos y clava una rodilla al rostro.","{at} en plum thai: rodilla, rodilla, codo. Ritmo letal.","{at} empuja la cabeza de {def} hacia abajo para meter el rodillazo.","{at} suelta una serie de uppercuts cortos desde el underhook. Cada uno suma.","{at} conecta un codo diagonal que abre la ceja de {def}.","{at} castiga los flancos con hooks cortos. {def} no puede respirar.","{at} sube la rodilla al h\xedgado desde el clinch. {def} hace una mueca de dolor.","Intercambio de codos por dentro. {at} sale con ventaja clara.","{at} aprieta contra la reja y desgasta a {def} con el peso del cuerpo.","{at} usa postura de grecorromana para imponer su dominio en el clinch.","{at} pega a {def} contra la reja y le pisa los pies. Desgaste puro.","{at} cambia los brazos en el clinch y gana la doble nuca.","{at} suelta codos cortos al romper el clinch. {def} sale tocado.","{def} gira y es \xe9l quien acaba con la espalda de {at} en la reja. Cambio de guion."],t.s)
A.c_=s(["{at} grabs {def} by the neck and drives knees into the stomach.","{at} works dirty boxing: uppercuts and short elbows on the inside.","{at} uses the over-under and punishes with repeated knees to the body.","{at} locks the double collar tie and spears a knee into {def}'s chest.","{at} controls the head and drops elbows onto {def}'s scalp.","{at} works the body in the clinch with hooks that give no rest.","{at} cracks {def}'s floating rib with a knee from the plum.","{at} drives a knee into {def}'s solar plexus. The air goes out of him.","{at} lands a side elbow that opens {def} up. Total control.","{at} uses the Muay Thai clinch and hammers the thigh with knees.","{at} locks both hands behind the head and spikes a knee to the face.","{at} in the Thai plum: knee, knee, elbow. Lethal rhythm.","{at} pulls {def}'s head down to set up the knee.","{at} rips off short uppercuts from the underhook. Every one counts.","{at} lands a diagonal elbow that splits {def}'s eyebrow.","{at} punishes the ribs with short hooks. {def} can't breathe.","{at} drives a knee into the liver from the clinch. {def} grimaces.","Elbow exchange on the inside. {at} comes out clearly ahead.","{at} pins him on the fence and wears {def} down with bodyweight.","{at} uses Greco-Roman posture to impose himself in the clinch.","{at} pins {def} against the fence and stomps on his feet. Pure attrition.","{at} switches his grips in the clinch and wins the double collar tie.","{at} lands short elbows as the clinch breaks. {def} comes out hurt.","{def} spins and it's {at}'s back that ends up on the fence. Change of script."],t.s)
A.hR=s(["{at} agarra a nuca de {def} e crava joelhadas no est\xf4mago.","{at} trabalha o boxe sujo: uppercuts e cotoveladas curtas por dentro.","{at} usa o over-under e castiga com joelhadas repetidas no corpo.","{at} fecha o duplo colar e crava uma joelhada no peito de {def}.","{at} controla a cabe\xe7a e desce cotoveladas no couro cabeludo de {def}.","{at} trabalha o corpo no clinch com ganchos que n\xe3o d\xe3o tr\xe9gua.","{at} acerta a costela flutuante de {def} com a joelhada do plum.","{at} sobe a joelhada no plexo de {def}. O ar sai de uma vez.","{at} mete um cotovelo lateral que abre {def}. Controle total.","{at} usa o clinch de muay thai e martela a coxa com joelhadas.","{at} trava as duas m\xe3os na nuca e crava uma joelhada no rosto.","{at} no plum tailand\xeas: joelhada, joelhada, cotovelada. Ritmo letal.","{at} puxa a cabe\xe7a de {def} para baixo e prepara a joelhada.","{at} solta uma s\xe9rie de uppercuts curtos do underhook. Cada um conta.","{at} acerta uma cotovelada diagonal que abre a sobrancelha de {def}.","{at} castiga as costelas com ganchos curtos. {def} n\xe3o consegue respirar.","{at} sobe a joelhada no f\xedgado desde o clinch. {def} faz careta de dor.","Troca de cotoveladas por dentro. {at} leva a melhor com clareza.","{at} prensa na grade e desgasta {def} com o peso do corpo.","{at} usa postura de greco-romana para impor dom\xednio no clinch.","{at} prende {def} na grade e pisa nos p\xe9s dele. Desgaste puro.","{at} troca as pegadas no clinch e ganha o duplo colar.","{at} solta cotoveladas curtas ao sair do clinch. {def} sai abalado.","{def} gira e quem acaba de costas na grade \xe9 {at}. Mudan\xe7a de roteiro."],t.s)
A.lU=new B.t(A.j,[A.kz,A.c_,A.hR],t.M)
A.cc=s(["{at} busca el overhand, pero {def} mueve la cabeza y responde con jab al cuerpo.","{at} dispara el jab, {def} lo desv\xeda con la derecha y sale de \xe1ngulo.","{at} lanza el cruzado y {def} esquiva con el torso, devolviendo patada al muslo.","Los dos se mueven midiendo distancias. Amagos, teeps y tanteo.","{def} lee el juego de pies a la perfecci\xf3n y frustra los intentos de {at}.","{at} intenta la combinaci\xf3n, pero {def} cierra la guardia y entra al clinch.","{at} lanza un high kick que {def} bloquea con el brazo. Duele igual.","Intercambio de jabs sin da\xf1o real. Los dos se respetan en la distancia.","{def} defiende en movimiento, impecable. {at} no encuentra el \xe1ngulo.","{def} suelta una combinaci\xf3n r\xe1pida que sorprende a {at}. Se cubre y recompone.","{def} clava un jab limpio mientras {at} prepara el siguiente ataque.","{def} se mueve bien y suma puntos con el jab antes de cubrirse.","{def} aprovecha un hueco y mete un uppercut corto. {at} lo acusa, pero avanza.","{def} dispara la derecha al cuerpo antes de que {at} tome el control.","{at} busca el overhook y falla. {def} contraataca con un teep al est\xf3mago.","Patada giratoria de {at}, bloqueada. {def} atrapa el pie y empuja.","{at} amaga abajo; {def} baja las manos y se come un jab en la nariz.","Los dos boxean a media distancia. Puro juego de pies y timing. Nadie cede.","{def} pivota hacia la izquierda y hace que {at} golpee el aire.","{at} avanza con la combinaci\xf3n, {def} atrapa el brazo y lo lleva a la reja.","{at} lanza el body kick \u2014 {def} lo atrapa y casi consigue el derribo.","{def} cambia de guardia y descoloca el ritmo de {at}. Pausa t\xe1ctica.","{at} dispara patada baja, {def} la pisa y contraataca con el cruzado.","Buen intercambio de amagos. Ninguno quiere entrar primero y exponerse.","{at} lanza un uppercut telegrafiado. {def} se aparta sin esfuerzo.","{def} usa el teep para mantener la distancia. {at} no consigue entrar.","{at} finta una y otra vez; {def} no pica. Paciencia t\xe1ctica.","{def} retrocede bien y lanza un jab de contra que frena a {at}.","{at} intenta el clinch, {def} empuja las caderas y se libera limpio.","{at} sobreextiende el gancho izquierdo. {def} se agacha y sale por la derecha.","Patada giratoria al cuerpo de {at}, bloqueada con el codo. Impacto amortiguado.","{def} trabaja el per\xedmetro de la jaula y esquiva cada embate de {at}.","Intercambio de teeps. Los dos miden la distancia con la pierna adelantada.","{at} lanza jab y cruzado; {def} desv\xeda y contraataca al cuerpo.","{at} busca el codo volador \u2014 {def} se agacha y el codo pasa por encima.","Finta de derribo de {at}. {def} hace el sprawl por instinto y contragolpea de pie.","{def} sale de \xe1ngulo con un hook corto que roza el ment\xf3n de {at}.","{at} lanza un high kick \u2014 {def} lo atrapa, hace equilibrio y no cae.","{at} avanza agresivo, {def} pega la espalda a la reja y aguanta el empuje.","{def} conecta jab, jab y rompe el ritmo de {at}, que se recompone.","{at} busca la patada alta y {def} se agacha. Silba el aire.","{at} se lanza con el overhand y se queda corto. {def} le hace pagar con el jab.","{at} amaga el derribo, pero {def} no se lo cree y le espera arriba.","{at} suelta el uno-dos y {def} rueda por debajo. Nada limpio.","{at} busca el gancho al h\xedgado y choca con el codo de {def}."],t.s)
A.dg=s(["{at} looks for the overhand, but {def} slips it and answers to the body.","{at} throws the jab, {def} parries with the right and steps off the angle.","{at} fires the cross and {def} rolls with it, answering with a thigh kick.","Both men circle, measuring distance. Feints, teeps and probing shots.","{def} reads the footwork perfectly and frustrates everything {at} tries.","{at} tries the combination, but {def} tightens up and takes it to the clinch.","{at} throws a head kick that {def} blocks with the arm. It still hurts.","A jab exchange with no real damage. Mutual respect at range.","{def} defends on the move, flawless. {at} can't find the angle.","{def} rips a quick combination that catches {at}. He covers and resets.","{def} lands a clean jab while {at} sets up his next attack.","{def} moves well and banks points with the jab before covering up.","{def} finds a gap and lands a short uppercut. {at} feels it but keeps coming.","{def} spears the right hand into the body before {at} can take over.","{at} reaches for the overhook and misses. {def} counters with a teep.","Spinning kick from {at}, blocked. {def} catches the foot and shoves.","{at} feints low; {def} drops his hands and eats a jab on the nose.","Both box at mid range. Pure footwork and timing. Neither gives an inch.","{def} pivots left and makes {at} punch thin air.","{at} walks in behind the combination, {def} traps the arm and drives him to the fence.","{at} throws the body kick \u2014 {def} catches it and nearly gets the takedown.","{def} switches stance and breaks {at}'s rhythm. A tactical pause.","{at} fires a low kick, {def} checks it and counters with the cross.","A good exchange of feints. Neither wants to commit first.","{at} throws a telegraphed uppercut. {def} steps away without effort.","{def} uses the teep to hold range. {at} cannot get inside.","{at} feints again and again; {def} doesn't bite. Tactical patience.","{def} retreats well and lands a counter jab that stops {at} cold.","{at} tries the clinch, {def} pushes the hips away and breaks clean.","{at} overextends on the left hook. {def} ducks and exits to the right.","Spinning body kick from {at}, blocked with the elbow. Impact absorbed.","{def} works the perimeter of the cage, avoiding everything {at} brings.","A teep exchange. Both measure distance with the lead leg.","{at} throws jab and cross; {def} parries and answers to the body.","{at} goes for the flying elbow \u2014 {def} ducks and it sails over.","Takedown feint from {at}. {def} sprawls on instinct and counters standing.","{def} steps off the angle with a short hook that grazes {at}'s chin.","{at} throws a head kick \u2014 {def} catches it, balances and stays up.","{at} walks him down, {def} puts his back on the fence and holds.","{def} lands jab, jab and breaks {at}'s rhythm. He resets.","{at} goes for the high kick and {def} ducks. It whistles through the air.","{at} lunges with the overhand and falls short. {def} makes him pay with the jab.","{at} feints the takedown, but {def} doesn't bite and waits for him up top.","{at} lets the one-two go and {def} rolls under it. Nothing clean.","{at} looks for the liver hook and runs into {def}'s elbow."],t.s)
A.l3=s(["{at} procura o overhand, mas {def} move a cabe\xe7a e responde no corpo.","{at} solta o jab, {def} desvia com a direita e sai pelo \xe2ngulo.","{at} solta o cruzado e {def} esquiva com o tronco, devolvendo chute na coxa.","Os dois circulam medindo a dist\xe2ncia. Fintas, teeps e sondagem.","{def} l\xea o jogo de pernas perfeitamente e frustra tudo que {at} tenta.","{at} tenta a combina\xe7\xe3o, mas {def} fecha a guarda e vai para o clinch.","{at} solta um high kick que {def} bloqueia com o bra\xe7o. D\xf3i igual.","Troca de jabs sem dano real. Respeito m\xfatuo na dist\xe2ncia.","{def} defende em movimento, impec\xe1vel. {at} n\xe3o acha o \xe2ngulo.","{def} solta uma combina\xe7\xe3o r\xe1pida que pega {at}. Ele se cobre e recomp\xf5e.","{def} acerta um jab limpo enquanto {at} prepara o pr\xf3ximo ataque.","{def} se movimenta bem e soma pontos com o jab antes de se cobrir.","{def} acha uma brecha e mete um uppercut curto. {at} sente, mas avan\xe7a.","{def} crava a direita no corpo antes de {at} assumir o controle.","{at} procura o overhook e erra. {def} contra-ataca com um teep.","Chute rodado de {at}, bloqueado. {def} agarra o p\xe9 e empurra.","{at} finge embaixo; {def} baixa as m\xe3os e leva um jab no nariz.","Os dois boxeiam na m\xe9dia dist\xe2ncia. Puro jogo de pernas e timing.","{def} pivoteia para a esquerda e faz {at} bater no ar.","{at} avan\xe7a com a combina\xe7\xe3o, {def} prende o bra\xe7o e leva para a grade.","{at} solta o body kick \u2014 {def} agarra e quase consegue a queda.","{def} troca de guarda e quebra o ritmo de {at}. Pausa t\xe1tica.","{at} solta chute baixo, {def} pisa nele e contra-ataca com o cruzado.","Boa troca de fintas. Nenhum quer entrar primeiro e se expor.","{at} solta um uppercut telegrafado. {def} se afasta sem esfor\xe7o.","{def} usa o teep para manter a dist\xe2ncia. {at} n\xe3o consegue entrar.","{at} finge uma e outra vez; {def} n\xe3o cai. Paci\xeancia t\xe1tica.","{def} recua bem e solta um jab de contra que trava {at}.","{at} tenta o clinch, {def} empurra o quadril e se solta limpo.","{at} estica demais o gancho de esquerda. {def} abaixa e sai pela direita.","Chute rodado no corpo de {at}, bloqueado com o cotovelo. Impacto absorvido.","{def} trabalha o per\xedmetro do cage e evita cada investida de {at}.","Troca de teeps. Os dois medem a dist\xe2ncia com a perna da frente.","{at} solta jab e cruzado; {def} desvia e responde no corpo.","{at} vai no cotovelo voador \u2014 {def} abaixa e o cotovelo passa por cima.","Finta de queda de {at}. {def} faz o sprawl por instinto e contragolpeia de p\xe9.","{def} sai pelo \xe2ngulo com um gancho curto que raspa o queixo de {at}.","{at} solta um high kick \u2014 {def} agarra, se equilibra e n\xe3o cai.","{at} avan\xe7a agressivo, {def} encosta na grade e segura o empurr\xe3o.","{def} acerta jab, jab e quebra o ritmo de {at}, que se recomp\xf5e.","{at} busca o chute alto e {def} se abaixa. O ar assobia.","{at} se lan\xe7a com o overhand e fica curto. {def} faz ele pagar com o jab.","{at} finta a queda, mas {def} n\xe3o acredita e espera por cima.","{at} solta o um-dois e {def} rola por baixo. Nada limpo.","{at} busca o gancho no f\xedgado e bate no cotovelo de {def}."],t.s)
A.m1=new B.t(A.j,[A.cc,A.dg,A.l3],t.M)
A.m4=new B.t(A.m8,[A.lR,A.lS,A.lZ,A.m_,A.lT,A.lX,A.m2,A.m3,A.m0,A.lW,A.lV,A.lY,A.lU,A.m1],B.aa("t<d,M<d,j<d>>>"))
A.m7={"judo|salir":0,"judo|pausa":1,"judo|f1":2,"judo|f2":3,"judo|plan.atacar":4,"judo|plan.esperar":5,"judo|plan.guardar":6,"judo|inicio":7,"judo|tanteo":8,"judo|contra":9,"judo|suelo":10,"judo|enpie":11,"judo|falta":12,"judo|faltafin":13,"judo|doses":14,"judo|cansado":15,"judo|esquina":16,"judo|grada":17,"judo|empate":18,"judo|siguen":19,"judo|un uchi-mata":20,"judo|un seoi-nage":21,"judo|un osoto-gari":22,"judo|un barrido que lo sienta":23,"judo|un seoi-nage perfecto":24,"judo|un uchi-mata de libro":25,"judo|una inmovilizaci\xf3n de veinte segundos":26,"judo|una inmovilizaci\xf3n de diez segundos":27,"judo|una inmovilizaci\xf3n de cinco segundos":28,"judo|una llave de brazo":29,"sambo|salir":30,"sambo|pausa":31,"sambo|f1":32,"sambo|f2":33,"sambo|plan.atacar":34,"sambo|plan.esperar":35,"sambo|plan.guardar":36,"sambo|inicio":37,"sambo|tanteo":38,"sambo|contra":39,"sambo|suelo":40,"sambo|enpie":41,"sambo|falta":42,"sambo|faltafin":43,"sambo|superior":44,"sambo|cansado":45,"sambo|esquina":46,"sambo|grada":47,"sambo|decide":48,"sambo|una proyecci\xf3n que lo deja de lado":49,"sambo|una proyecci\xf3n sobre la espalda":50,"sambo|un desequilibrio":51,"sambo|una inmovilizaci\xf3n de veinte segundos":52,"sambo|una inmovilizaci\xf3n corta":53,"sambo|una llave de pierna":54,"sambo|una proyecci\xf3n perfecta, sin caer con \xe9l":55,"combatSambo|salir":56,"combatSambo|pausa":57,"combatSambo|f1":58,"combatSambo|f2":59,"combatSambo|plan.atacar":60,"combatSambo|plan.esperar":61,"combatSambo|plan.guardar":62,"combatSambo|inicio":63,"combatSambo|tanteo":64,"combatSambo|contra":65,"combatSambo|suelo":66,"combatSambo|enpie":67,"combatSambo|falta":68,"combatSambo|faltafin":69,"combatSambo|superior":70,"combatSambo|cansado":71,"combatSambo|esquina":72,"combatSambo|grada":73,"combatSambo|decide":74,"combatSambo|una proyecci\xf3n sobre la espalda":75,"combatSambo|un derribo":76,"combatSambo|un golpe que lo tumba":77,"combatSambo|una combinaci\xf3n limpia":78,"combatSambo|una inmovilizaci\xf3n":79,"combatSambo|golpes desde arriba":80,"combatSambo|un golpe del que no se levanta":81,"combatSambo|una llave de pierna":82,"combatSambo|una estrangulaci\xf3n":83,"jiujitsu|salir":84,"jiujitsu|pausa":85,"jiujitsu|f1":86,"jiujitsu|f2":87,"jiujitsu|plan.atacar":88,"jiujitsu|plan.esperar":89,"jiujitsu|plan.guardar":90,"jiujitsu|inicio":91,"jiujitsu|tanteo":92,"jiujitsu|contra":93,"jiujitsu|suelo":94,"jiujitsu|enpie":95,"jiujitsu|falta":96,"jiujitsu|faltafin":97,"jiujitsu|cansado":98,"jiujitsu|esquina":99,"jiujitsu|grada":100,"jiujitsu|decide":101,"jiujitsu|un derribo":102,"jiujitsu|un tir\xf3n a guardia y un raspado":103,"jiujitsu|un pase de guardia":104,"jiujitsu|un raspado":105,"jiujitsu|la montada":106,"jiujitsu|la espalda con los ganchos":107,"jiujitsu|la rodilla en el vientre":108,"jiujitsu|una estrangulaci\xf3n con la solapa":109,"jiujitsu|una llave de brazo":110,"sinGi|salir":111,"sinGi|pausa":112,"sinGi|plan.atacar":113,"sinGi|plan.esperar":114,"sinGi|plan.guardar":115,"sinGi|inicio":116,"sinGi|tanteo":117,"sinGi|contra":118,"sinGi|suelo":119,"sinGi|enpie":120,"sinGi|cansado":121,"sinGi|esquina":122,"sinGi|grada":123,"sinGi|decide":124,"sinGi|un derribo":125,"sinGi|un derribo pasando la guardia":126,"sinGi|un pase de guardia":127,"sinGi|un raspado":128,"sinGi|la espalda con los ganchos":129,"sinGi|la montada":130,"sinGi|una estrangulaci\xf3n por la espalda":131,"sinGi|una llave de tal\xf3n":132,"sinGi|una guillotina":133,"sinGi|ver.inicio":134,"sinGi|ver.un derribo":135,"sinGi|ver.un derribo pasando la guardia":136,"sinGi|ver.un pase de guardia":137,"sinGi|ver.un raspado":138,"sinGi|ver.la espalda con los ganchos":139,"sinGi|ver.la montada":140,"soloSumision|salir":141,"soloSumision|pausa":142,"soloSumision|plan.atacar":143,"soloSumision|plan.esperar":144,"soloSumision|plan.guardar":145,"soloSumision|inicio":146,"soloSumision|tanteo":147,"soloSumision|contra":148,"soloSumision|suelo":149,"soloSumision|enpie":150,"soloSumision|cansado":151,"soloSumision|esquina":152,"soloSumision|grada":153,"soloSumision|decide":154,"soloSumision|un derribo que no punt\xfaa":155,"soloSumision|una entrada a las piernas":156,"soloSumision|un pase de guardia":157,"soloSumision|la espalda con los ganchos":158,"soloSumision|una llave de tal\xf3n":159,"soloSumision|una estrangulaci\xf3n por la espalda":160,"soloSumision|una llave de brazo":161,"soloSumision|una guillotina":162,"combateDeSuelo|salir":163,"combateDeSuelo|pausa":164,"combateDeSuelo|plan.atacar":165,"combateDeSuelo|plan.esperar":166,"combateDeSuelo|plan.guardar":167,"combateDeSuelo|inicio":168,"combateDeSuelo|tanteo":169,"combateDeSuelo|contra":170,"combateDeSuelo|suelo":171,"combateDeSuelo|enpie":172,"combateDeSuelo|cansado":173,"combateDeSuelo|esquina":174,"combateDeSuelo|grada":175,"combateDeSuelo|decide":176,"combateDeSuelo|un derribo":177,"combateDeSuelo|palmas desde arriba":178,"combateDeSuelo|un pase de guardia":179,"combateDeSuelo|la espalda con los ganchos":180,"combateDeSuelo|palmas que obligan a parar":181,"combateDeSuelo|una llave de tal\xf3n":182,"combateDeSuelo|una estrangulaci\xf3n":183,"libre|salir":184,"libre|pausa":185,"libre|f1":186,"libre|f2":187,"libre|plan.atacar":188,"libre|plan.esperar":189,"libre|plan.guardar":190,"libre|inicio":191,"libre|tanteo":192,"libre|contra":193,"libre|suelo":194,"libre|enpie":195,"libre|falta":196,"libre|superior":197,"libre|descanso":198,"libre|cansado":199,"libre|esquina":200,"libre|grada":201,"libre|decide":202,"libre|un derribo a una pierna":203,"libre|un derribo a dos piernas":204,"libre|un paso atr\xe1s que lo saca del c\xedrculo":205,"libre|un volteo":206,"libre|una cadena de volteos":207,"libre|una proyecci\xf3n de cuatro":208,"libre|la espalda pegada al tapiz":209,"greco|salir":210,"greco|pausa":211,"greco|plan.atacar":212,"greco|plan.esperar":213,"greco|plan.guardar":214,"greco|inicio":215,"greco|tanteo":216,"greco|contra":217,"greco|suelo":218,"greco|enpie":219,"greco|superior":220,"greco|descanso":221,"greco|cansado":222,"greco|esquina":223,"greco|grada":224,"greco|decide":225,"greco|un derribo con agarre al cuerpo":226,"greco|un empuj\xf3n que lo saca del c\xedrculo":227,"greco|un punto por pasividad del otro":228,"greco|un volteo desde el suelo":229,"greco|un suplex":230,"greco|un suplex de los de cinco":231,"greco|la espalda pegada al tapiz":232,"universitaria|salir":233,"universitaria|pausa":234,"universitaria|f1":235,"universitaria|f2":236,"universitaria|plan.atacar":237,"universitaria|plan.esperar":238,"universitaria|plan.guardar":239,"universitaria|inicio":240,"universitaria|tanteo":241,"universitaria|contra":242,"universitaria|suelo":243,"universitaria|enpie":244,"universitaria|falta":245,"universitaria|faltafin":246,"universitaria|superior":247,"universitaria|descanso":248,"universitaria|cansado":249,"universitaria|esquina":250,"universitaria|grada":251,"universitaria|empate":252,"universitaria|decide":253,"universitaria|un derribo":254,"universitaria|una escapada":255,"universitaria|una inversi\xf3n":256,"universitaria|un control casi con la espalda en el tapiz":257,"universitaria|un minuto de m\xe1s encima":258,"universitaria|la espalda pegada al tapiz":259,"karate|salir":260,"karate|pausa":261,"karate|f1":262,"karate|f2":263,"karate|plan.atacar":264,"karate|plan.esperar":265,"karate|plan.guardar":266,"karate|inicio":267,"karate|tanteo":268,"karate|contra":269,"karate|falta":270,"karate|faltafin":271,"karate|superior":272,"karate|cansado":273,"karate|esquina":274,"karate|grada":275,"karate|decide":276,"karate|un pu\xf1o que nadie ve salir":277,"karate|un pu\xf1o a la contra":278,"karate|una patada al cuerpo":279,"karate|una patada a la cabeza":280,"karate|un barrido con remate":281,"taekwondo|salir":282,"taekwondo|pausa":283,"taekwondo|f1":284,"taekwondo|f2":285,"taekwondo|plan.atacar":286,"taekwondo|plan.esperar":287,"taekwondo|plan.guardar":288,"taekwondo|inicio":289,"taekwondo|tanteo":290,"taekwondo|contra":291,"taekwondo|falta":292,"taekwondo|faltasasalto":293,"taekwondo|superior":294,"taekwondo|asalto":295,"taekwondo|cansado":296,"taekwondo|esquina":297,"taekwondo|grada":298,"taekwondo|decide":299,"taekwondo|una patada al peto":300,"taekwondo|una patada a la cabeza":301,"taekwondo|un pu\xf1o al peto":302,"taekwondo|una patada en giro al peto":303,"taekwondo|una patada en giro a la cabeza":304,"sanda|salir":305,"sanda|pausa":306,"sanda|f1":307,"sanda|f2":308,"sanda|plan.atacar":309,"sanda|plan.esperar":310,"sanda|plan.guardar":311,"sanda|inicio":312,"sanda|tanteo":313,"sanda|contra":314,"sanda|falta":315,"sanda|faltafin":316,"sanda|superior":317,"sanda|asalto":318,"sanda|cansado":319,"sanda|esquina":320,"sanda|grada":321,"sanda|decide":322,"sanda|una patada al cuerpo":323,"sanda|una patada baja":324,"sanda|un pu\xf1o limpio":325,"sanda|una proyecci\xf3n agarrando la pierna":326,"sanda|una patada a la cabeza":327,"sanda|un empuj\xf3n que saca al otro de la plataforma":328,"sanda|una patada lateral que lo tumba":329,"boxeoAmateur|salir":330,"boxeoAmateur|pausa":331,"boxeoAmateur|f1":332,"boxeoAmateur|f2":333,"boxeoAmateur|plan.atacar":334,"boxeoAmateur|plan.esperar":335,"boxeoAmateur|plan.guardar":336,"boxeoAmateur|inicio":337,"boxeoAmateur|tanteo":338,"boxeoAmateur|contra":339,"boxeoAmateur|falta":340,"boxeoAmateur|faltafin":341,"boxeoAmateur|asalto":342,"boxeoAmateur|cansado":343,"boxeoAmateur|esquina":344,"boxeoAmateur|grada":345,"boxeoAmateur|decide":346,"boxeoAmateur|un jab que marca el ritmo":347,"boxeoAmateur|un directo limpio":348,"boxeoAmateur|una combinaci\xf3n de tres":349,"boxeoAmateur|un gancho al cuerpo":350,"boxeoAmateur|un golpe que obliga a contar":351,"boxeoAmateur|un golpe del que no se levanta":352,"muayAmateur|salir":353,"muayAmateur|pausa":354,"muayAmateur|f1":355,"muayAmateur|f2":356,"muayAmateur|plan.atacar":357,"muayAmateur|plan.esperar":358,"muayAmateur|plan.guardar":359,"muayAmateur|inicio":360,"muayAmateur|tanteo":361,"muayAmateur|contra":362,"muayAmateur|falta":363,"muayAmateur|faltafin":364,"muayAmateur|asalto":365,"muayAmateur|cansado":366,"muayAmateur|esquina":367,"muayAmateur|grada":368,"muayAmateur|decide":369,"muayAmateur|una patada al costado":370,"muayAmateur|una rodilla en el agarre":371,"muayAmateur|un pu\xf1o limpio":372,"muayAmateur|un barrido que lo tumba":373,"muayAmateur|un codo":374,"muayAmateur|una patada a la cabeza":375,"muayAmateur|una rodilla que lo dobla":376,"fullContact|salir":377,"fullContact|pausa":378,"fullContact|f1":379,"fullContact|f2":380,"fullContact|plan.atacar":381,"fullContact|plan.esperar":382,"fullContact|plan.guardar":383,"fullContact|inicio":384,"fullContact|tanteo":385,"fullContact|contra":386,"fullContact|falta":387,"fullContact|faltafin":388,"fullContact|asalto":389,"fullContact|cansado":390,"fullContact|esquina":391,"fullContact|grada":392,"fullContact|decide":393,"fullContact|una patada lateral al cuerpo":394,"fullContact|un pu\xf1o limpio":395,"fullContact|una combinaci\xf3n de manos":396,"fullContact|una patada a la cabeza":397,"fullContact|una patada en giro":398,"fullContact|un golpe que obliga a contar":399,"fullContact|un golpe del que no se levanta":400,"boxeo|estudio":401,"boxeo|cabeza":402,"boxeo|combo":403,"boxeo|cuerpo":404,"boxeo|falla":405,"boxeo|cruce":406,"boxeo|paliza":407,"boxeo|final.asalto":408,"boxeo|grada":409,"boxeo|arbitro":410,"boxeo|cae":411,"boxeo|nollega":412,"boxeo|tercera":413,"boxeo|contra":414,"boxeo|contrako":415,"boxeo|ko.cruzado":416,"boxeo|ko.gancho":417,"boxeo|ko.uppercut":418,"boxeo|ko.higado":419,"boxeo|esq.respira":420,"boxeo|esq.presion":421,"boxeo|esq.cuidado":422,"boxeo|esq.ajuste":423,"sinGuantes|estudio":424,"sinGuantes|cabeza":425,"sinGuantes|combo":426,"sinGuantes|cuerpo":427,"sinGuantes|falla":428,"sinGuantes|cruce":429,"sinGuantes|paliza":430,"sinGuantes|sangre":431,"sinGuantes|final.asalto":432,"sinGuantes|grada":433,"sinGuantes|arbitro":434,"sinGuantes|cae":435,"sinGuantes|nollega":436,"sinGuantes|tercera":437,"sinGuantes|contra":438,"sinGuantes|contrako":439,"sinGuantes|ko.cruzado":440,"sinGuantes|ko.gancho":441,"sinGuantes|ko.uppercut":442,"sinGuantes|ko.higado":443,"sinGuantes|esq.respira":444,"sinGuantes|esq.presion":445,"sinGuantes|esq.cuidado":446,"sinGuantes|esq.ajuste":447,"kickboxing|estudio":448,"kickboxing|cabeza":449,"kickboxing|combo":450,"kickboxing|cuerpo":451,"kickboxing|piernas":452,"kickboxing|falla":453,"kickboxing|cruce":454,"kickboxing|paliza":455,"kickboxing|final.asalto":456,"kickboxing|grada":457,"kickboxing|arbitro":458,"kickboxing|cae":459,"kickboxing|nollega":460,"kickboxing|tercera":461,"kickboxing|contra":462,"kickboxing|contrako":463,"kickboxing|ko.cruzado":464,"kickboxing|ko.gancho":465,"kickboxing|ko.uppercut":466,"kickboxing|ko.patadaAlta":467,"kickboxing|ko.rodilla":468,"kickboxing|ko.higado":469,"kickboxing|ko.patadaBaja":470,"kickboxing|esq.respira":471,"kickboxing|esq.presion":472,"kickboxing|esq.cuidado":473,"kickboxing|esq.ajuste":474,"muayThai|estudio":475,"muayThai|cabeza":476,"muayThai|combo":477,"muayThai|cuerpo":478,"muayThai|piernas":479,"muayThai|falla":480,"muayThai|cruce":481,"muayThai|clinch":482,"muayThai|paliza":483,"muayThai|final.asalto":484,"muayThai|grada":485,"muayThai|arbitro":486,"muayThai|cae":487,"muayThai|nollega":488,"muayThai|tercera":489,"muayThai|contra":490,"muayThai|contrako":491,"muayThai|ko.cruzado":492,"muayThai|ko.gancho":493,"muayThai|ko.uppercut":494,"muayThai|ko.patadaAlta":495,"muayThai|ko.rodilla":496,"muayThai|ko.codo":497,"muayThai|ko.higado":498,"muayThai|ko.patadaBaja":499,"muayThai|esq.respira":500,"muayThai|esq.presion":501,"muayThai|esq.cuidado":502,"muayThai|esq.ajuste":503,"lethwei|estudio":504,"lethwei|cabeza":505,"lethwei|combo":506,"lethwei|cuerpo":507,"lethwei|piernas":508,"lethwei|falla":509,"lethwei|cruce":510,"lethwei|clinch":511,"lethwei|paliza":512,"lethwei|sangre":513,"lethwei|final.asalto":514,"lethwei|grada":515,"lethwei|arbitro":516,"lethwei|cae":517,"lethwei|tiempo":518,"lethwei|nollega":519,"lethwei|tercera":520,"lethwei|contra":521,"lethwei|contrako":522,"lethwei|ko.cruzado":523,"lethwei|ko.gancho":524,"lethwei|ko.uppercut":525,"lethwei|ko.patadaAlta":526,"lethwei|ko.rodilla":527,"lethwei|ko.codo":528,"lethwei|ko.higado":529,"lethwei|ko.patadaBaja":530,"lethwei|esq.respira":531,"lethwei|esq.presion":532,"lethwei|esq.cuidado":533,"lethwei|esq.ajuste":534}
A.W=s(["Salir al tatami"],t.s)
A.ki=s(["Hay veinte minutos. Agua, la chaqueta del ch\xe1ndal por encima del judogi y otra vez al tatami."],t.s)
A.kH=s(["shido"],t.s)
A.kI=s(["shidos"],t.s)
A.ed=s(["Buscas tu agarre y entras a proyectar. Cansa, y te pueden contrar."],t.s)
A.eB=s(["Le dejas entrar para devolv\xe9rsela. Mucho rato as\xed es shido."],t.s)
A.eu=s(["Brazos r\xedgidos y agarre cortado. Solo vale si vas por delante."],t.s)
A.h6=s(["Saludo. Medio paso adelante. Hajime.","Os salud\xe1is sin miraros. El \xe1rbitro dice hajime y los dos van a por la solapa."],t.s)
A.hP=s(["Pelea de agarres. {0} quiere la solapa; {1} se la quita tres veces.","{0} amaga el ashi-waza y {1} ni pesta\xf1ea.","{0} entra a seoi-nage y {1} le frena con la cadera.","Manga y solapa para {0}. Tira, y {1} no se mueve del sitio.","{0} salta por encima del barrido de {1}.","{0} mete la pierna para el uchi-mata y {1} se la esquiva de lado.","Los dos con el cintur\xf3n por las rodillas. El \xe1rbitro pide que se arreglen el judogi.","Mate. Vuelven a las marcas sopl\xe1ndose los dedos.","{0} busca la espalda por encima y {1} agacha la cabeza a tiempo."],t.s)
A.dY=s(["{0} entra corto a proyectar y {1} ya estaba detr\xe1s.","{0} gira un instante antes de tener el agarre. {1} no lo perdona.","Kaeshi. {0} mete la pierna y {1} se la devuelve."],t.s)
A.iz=s(["{0} se hace bola en el tatami. {1} busca por d\xf3nde meter la mano.","Ne-waza. {0} intenta sacar la pierna que {1} le tiene atrapada.","{0} aprieta la solapa contra el cuello. {1} aguanta con la barbilla pegada al pecho.","{0} rueda para que no le pongan la espalda en el suelo. {1} rueda con \xe9l."],t.s)
A.jh=s(["Mate. En el suelo ya no avanzaba nadie.","El \xe1rbitro los manda levantar. Los dos se recolocan la chaqueta despacio, que tambi\xe9n es descansar."],t.s)
A.h3=s(["Shido para {0}: demasiado rato sin atacar.","Shido para {0} por ataque falso. Se tir\xf3 al suelo sin intentar nada.","Shido para {0}. Agarre defensivo, los brazos como dos palos.","Shido para {0} por salirse del tatami."],t.s)
A.dI=s(["Tercer shido para {0}. Hansoku-make: descalificado."],t.s)
A.hb=s(["Waza-ari awasete ippon. {0} lo cierra con dos."],t.s)
A.f7=s(["A {0} se le abren los dedos. Ya no le aguanta el agarre.","{0} se ata el cintur\xf3n muy despacio. Necesita esos diez segundos."],t.s)
A.kl=s(["Desde la silla, en cuanto paran: \xab\xa1La manga, primero la manga!\xbb","El entrenador de {0} hace con las manos el gesto de girar."],t.s)
A.hy=s(["Un \xabooh\xbb largo en la grada: es por el tatami de al lado.","Medio pabell\xf3n mira al videoarbitraje. No hay nada."],t.s)
A.jJ=s(["Se acaba el tiempo y siguen iguales. T\xe9cnica de oro: el primero que marque."],t.s)
A.ex=s(["Siguen en la t\xe9cnica de oro. Nadie se va a casa sin que uno marque.","Otra vuelta de t\xe9cnica de oro. Los judogis pesan el doble."],t.s)
A.i0=s(["Uchi-mata de {0}. {1} cae de lado. Waza-ari.","{0} levanta la pierna por dentro y {1} vuela medio giro. Waza-ari.","A la segunda, el uchi-mata de {0} entra. Waza-ari."],t.s)
A.dO=s(["Seoi-nage bajo de {0}. {1} rueda sobre el hombro. Waza-ari.","{0} se mete debajo y se carga a {1} a la espalda. Waza-ari.","De rodillas, seoi-nage de {0}. No cae plano del todo: waza-ari."],t.s)
A.hM=s(["Osoto-gari de {0}. Le siega la pierna y {1} cae hacia atr\xe1s. Waza-ari.","{0} pecho con pecho, osoto-gari. {1} se tuerce en el aire y lo deja en waza-ari."],t.s)
A.iP=s(["De-ashi-barai de {0}. {1} se queda sentado. Yuko.","{0} le barre el pie justo cuando lo apoya. {1} al suelo, yuko.","Ko-uchi de {0}. Peque\xf1o, a tiempo. Yuko."],t.s)
A.jm=s(["Seoi-nage de {0}. {1} cae plano y suena en todo el pabell\xf3n. Ippon.","{0} se gira y {1} ya est\xe1 mirando los focos. Ippon."],t.s)
A.ls=s(["Uchi-mata de {0}, de los que se ense\xf1an a los ni\xf1os. Ippon.","{0} sube la pierna, {1} sube con ella y baja de espaldas. Ippon."],t.s)
A.jZ=s(["Osaekomi. {0} pesa cada vez m\xe1s. Veinte segundos: ippon.","Kesa-gatame de {0}. {1} patalea hasta el diecinueve. Ippon."],t.s)
A.l5=s(["Osaekomi de {0}. {1} atrapa una pierna a los doce segundos. Waza-ari.","{0} le controla por los cuatro costados. {1} sale por la cabeza, tarde. Waza-ari."],t.s)
A.kw=s(["{0} le tiene la espalda en el suelo seis segundos. Yuko, y {1} se escapa.","Osaekomi corto de {0}. {1} hace el puente y se va. Yuko."],t.s)
A.dd=s(["Juji-gatame de {0}. {1} junta las manos hasta que no puede. Palmea. Ippon.","{0} no suelta el brazo desde la ca\xedda. Lo estira y {1} da dos palmadas. Ippon."],t.s)
A.p=s(["Salir al tapiz"],t.s)
A.hT=s(["Hay veinte minutos. Agua, las botas flojas y la chaqueta roja a secar."],t.s)
A.F=s(["aviso"],t.s)
A.G=s(["avisos"],t.s)
A.es=s(["Agarras la chaqueta y proyectas. Si caes t\xfa primero, punt\xfaa \xe9l."],t.s)
A.d5=s(["Le dejas venir y le buscas la pierna. El \xe1rbitro no espera siempre."],t.s)
A.lc=s(["Le tapas el cintur\xf3n y le gastas los minutos. Solo vale si vas por delante."],t.s)
A.eK=s(["Rojo contra azul. Os dais la mano y suena el silbato.","Chaqueta apretada, botas atadas. El \xe1rbitro os junta en el c\xedrculo."],t.s)
A.dL=s(["{0} le coge el cintur\xf3n por encima y {1} se lo arranca de las manos.","Los dos agarrados de las hombreras, frente con frente.","{0} se tira a por el tobillo y {1} retira el pie a tiempo.","{0} prueba la cadera. {1} se queda pegado como si pesara el doble.","{0} amaga a la pierna para subir a la chaqueta. {1} no compra.","Salen del c\xedrculo agarrados. Otra vez al centro.","{0} cruza los brazos y no le deja a {1} ni una manga.","{0} engancha la pierna por dentro. {1} salta a la pata coja y se suelta."],t.s)
A.jd=s(["{0} entra a la pierna con la cabeza baja. {1} le esperaba con el cintur\xf3n cogido.","{0} tira hacia atr\xe1s un segundo de m\xe1s y {1} se le echa encima.","{0} quiere cargarlo y es {1} quien le carga a \xe9l."],t.s)
A.iA=s(["{0} le pasa el brazo bajo la rodilla. {1} esconde el pie.","{0} se enrosca para que no le aplasten la espalda. {1} tira de la chaqueta.","Los dos con una pierna del otro cogida. Gana quien se siente primero.","{0} pesa sobre el pecho y {1} empuja con la bota."],t.s)
A.iK=s(["Silbato. En el suelo no sale nada: de pie.","El \xe1rbitro da dos palmadas y los levanta."],t.s)
A.iJ=s(["Aviso para {0} por no atacar.","Aviso para {0}. Huye del agarre por el borde del c\xedrculo.","Aviso para {0} por sujetar sin buscar nada."],t.s)
A.hj=s(["\xdaltimo aviso para {0}. El \xe1rbitro cruza los brazos: descalificado."],t.s)
A.ff=s(["Ocho de diferencia. El \xe1rbitro lo para: victoria antes de tiempo de {0}."],t.s)
A.jq=s(["{0} mira el reloj con las manos en las hombreras del otro.","A {0} ya no le cierra la mano sobre el cintur\xf3n."],t.s)
A.dW=s(["Desde la esquina de {0}: \xab\xa1A la pierna, a la pierna!\xbb","El segundo de {0} se golpea la cadera: que gire m\xe1s."],t.s)
A.df=s(["Alguien grita consejos en ruso desde la \xfaltima fila.","Alguien ondea una bandera m\xe1s grande que \xe9l."],t.s)
A.jn=s(["Ni un punto entre los dos. Los jueces se quedan con {0}."],t.s)
A.eW=s(["{0} lo gira por la chaqueta y {1} cae de costado. Dos.","Cadera de {0}. {1} se tuerce en el aire y salva dos de los cuatro.","{0} le levanta por el cintur\xf3n y lo deja caer de lado. Dos."],t.s)
A.fZ=s(["{0} le saca los pies del suelo. {1} cae de espaldas con \xe9l encima. Cuatro.","Por encima del hombro. {0} aterriza plano. Cuatro para {1}."],t.s)
A.cG=s(["{0} tira de la manga y {1} pone una rodilla. Uno.","Tir\xf3n de {0} y {1} apoya la mano en el tapiz. Uno.","{0} le pisa el paso y {1} se va sentado. Uno."],t.s)
A.eU=s(["{0} pecho contra pecho, veinte segundos enteros. Cuatro.","{0} hace el puente cuatro veces. {1} no se despega. Veinte segundos, cuatro."],t.s)
A.cf=s(["{0} le sujeta doce segundos hasta que {1} se escurre. Dos.","Espalda de {0} en el tapiz. Diez, once... se sale. Dos para {1}."],t.s)
A.jI=s(["{0} se queda con el pie, junta la cadera y {1} golpea el tapiz.","Llave de rodilla de {0}. {1} grita antes de palmear. Se acab\xf3."],t.s)
A.ln=s(["{0} lo lanza y se queda de pie mir\xe1ndolo. Victoria total.","{0} cae de espaldas. {1} no ha doblado ni una rodilla. Victoria total."],t.s)
A.kX=s(["Hay veinte minutos. Hielo en la ceja, casco al suelo y vendas nuevas."],t.s)
A.cl=s(["Golpe para tapar la entrada y a la chaqueta. Te expones a las dos cosas."],t.s)
A.d6=s(["Casco alto y a la contra. Si no sales, llega el aviso."],t.s)
A.fv=s(["Agarras, pegas la cabeza a su pecho y que corra el reloj. Solo si vas por delante."],t.s)
A.cw=s(["Os miran los guantes y las espinilleras. Choque de manos y silbato.","Casco azul contra casco rojo. El \xe1rbitro pregunta dos veces si est\xe1is listos."],t.s)
A.ja=s(["{0} tira la derecha para agarrar la solapa. {1} le cambia el paso.","Patada baja de {0} que {1} frena con la espinillera.","{0} le coge la chaqueta y pega con la otra mano. {1} se agacha.","Se les giran los cascos a los dos. El \xe1rbitro para y se los coloca.","{0} amaga arriba para entrar a la cintura. {1} ya ten\xeda la cadera atr\xe1s.","{0} aparta la mano de {1} de su cintur\xf3n y sale por el lado.","Se separan y los dos se tocan la misma ceja.","{0} busca la rodilla en el agarre y {1} le aplasta los brazos."],t.s)
A.k5=s(["{0} entra a golpear y se encuentra la cadera de {1} debajo.","{0} baja la mano para agarrar. {1} pega por ese hueco.","{0} patea y {1} se queda con la pierna."],t.s)
A.eo=s(["{0} golpea por encima del casco. {1} le busca el tobillo.","{0} se agarra a la chaqueta de {1} para que no pueda levantar el brazo.","{0} mete el antebrazo bajo la barbilla. El casco estorba a los dos.","{0} se da la vuelta y {1} le sigue enganchado al cintur\xf3n."],t.s)
A.fy=s(["Silbato. De pie, y a pegar otra vez.","El \xe1rbitro los separa en el suelo y les se\xf1ala el centro."],t.s)
A.bX=s(["Aviso para {0} por dar vueltas al c\xedrculo.","Aviso para {0}: agarra y no hace nada.","Aviso para {0} por salirse del tapiz cada vez que le aprietan."],t.s)
A.iE=s(["Un aviso m\xe1s para {0} y era el \xfaltimo. Descalificado."],t.s)
A.hv=s(["Ocho de diferencia. El \xe1rbitro se mete en medio y le quita el casco a {0} como ganador."],t.s)
A.hW=s(["{0} respira dentro del casco como un buzo.","{0} baja las manos al separarse. Le pesan los guantes."],t.s)
A.jk=s(["Desde la esquina de {0}: \xab\xa1Pega y agarra! \xa1Pega y agarra!\xbb","Alguien le grita a {0} que se olvide de la cabeza y vaya a la chaqueta."],t.s)
A.kR=s(["Cada golpe en el casco suena a madera. La grada los cuenta.","Los de la primera fila se echan atr\xe1s: el tapiz se les viene encima."],t.s)
A.bU=s(["Todo igual en la mesa. Los jueces levantan el color de {0}."],t.s)
A.hK=s(["{0} lo saca del suelo por la chaqueta y {1} cae plano. Cuatro.","Golpe, giro y {0} de espaldas en el tapiz. Cuatro para {1}."],t.s)
A.lD=s(["{0} se cuela bajo la derecha de {1} y lo sienta. Dos.","Derribo de {0} agarrando chaqueta y pierna. Dos.","{0} le barre mientras le pega. {1} no sabe por d\xf3nde ha ca\xeddo. Dos."],t.s)
A.jl=s(["Derecha de {0} por fuera del casco. {1} toca el tapiz y le cuentan. Cuatro.","Rodillazo de {0} al entrar {1}. Al suelo, cuenta y cuatro puntos."],t.s)
A.eX=s(["Dos manos y una patada de {0}. Los jueces dan uno.","{0} le cuela el directo entre los guantes. Uno.","{0} pega, sale y vuelve a pegar. Uno."],t.s)
A.dK=s(["{0} le clava los hombros al tapiz con la chaqueta. Dos.","{0} no encuentra por d\xf3nde salir de debajo. Dos para {1}."],t.s)
A.cS=s(["{0} se incorpora y suelta tres sobre el casco. Dos.","{0} sujeta la solapa con una mano y golpea con la otra. Dos."],t.s)
A.f6=s(["{0} le encuentra la barbilla por debajo del casco. {1} no se levanta.","Codo de {0} al romper el agarre. El \xe1rbitro ni cuenta."],t.s)
A.dm=s(["{0} cae hacia atr\xe1s con el pie en la axila. {1} golpea el tapiz.","{0} quiso levantarse y dej\xf3 la pierna. {1} no la devuelve hasta que se rinde."],t.s)
A.c9=s(["{0} cruza la solapa por debajo del casco y aprieta. {1} palmea.","{0} le coge la espalda y cierra el brazo. Dos palmadas de {1}."],t.s)
A.iD=s(["Hay veinte minutos. Agua, los antebrazos en alto y a cambiar de kimono, que este ya no seca."],t.s)
A.j1=s(["falta"],t.s)
A.j2=s(["faltas"],t.s)
A.c4=s(["Pasar o raspar, sin esperar. Si te equivocas, te ganan la posici\xf3n."],t.s)
A.jT=s(["Guardia cerrada y paciencia. A los veinte segundos te miran mal."],t.s)
A.ic=s(["Agarras el pantal\xf3n y no sueltas la posici\xf3n. Solo vale si vas por delante."],t.s)
A.fm=s(["Choc\xe1is la mano, luego el pu\xf1o. El \xe1rbitro baja el brazo.","\xdaltimo tir\xf3n al cintur\xf3n. Combate."],t.s)
A.kr=s(["{0} agarra la solapa y se piensa si tirar a guardia.","Los dos agachados, agarrados del cuello del kimono. Nadie se sienta el primero.","{0} entra a la pierna y {1} le aplasta con el pecho.","{0} rompe el agarre de {1} con las dos manos. Suena a tela.","{0} pide un momento para atarse el cintur\xf3n.","{0} salta a la guardia y {1} da un paso atr\xe1s.","Pelea de mangas. Avanza un cent\xedmetro {0}, otro {1}."],t.s)
A.di=s(["{0} se apoya demasiado y {1} le lee el peso.","{0} estira el brazo para pasar. {1} llevaba un rato esper\xe1ndolo.","{0} suelta la manga un instante. {1} no necesitaba m\xe1s."],t.s)
A.dV=s(["{0} tiene la guardia de ara\xf1a puesta. {1} se quita un pie del b\xedceps y aparece el otro.","{0} aprieta la rodilla para partir la media guardia. {1} no la suelta.","{0} mete la solapa de {1} por detr\xe1s de su propia pierna. Un nudo de kimonos.","{0} tiene los dos pantalones cogidos y torea a un lado. {1} le sigue con la cadera.","{0} busca la cruz en el cuello. {1} baja la barbilla y espera.","{0} se queda de tortuga. {1} le pasea por encima buscando el gancho."],t.s)
A.jO=s(["Se salen del \xe1rea. El \xe1rbitro los trae al centro, de pie.","{0} se levanta y {1} tambi\xe9n. Vuelta a empezar."],t.s)
A.ih=s(["Falta de combatividad de {0}. El \xe1rbitro cuenta con los dedos.","Falta para {0}: lleva veinte segundos abrazado sin moverse.","Falta para {0} por agarrar por dentro de la manga."],t.s)
A.lr=s(["Cuarta falta de {0}. Descalificado, con el combate a medias."],t.s)
A.ht=s(["A {0} no le cierran las manos. Los antebrazos, como piedras.","{0} apoya la frente en el pecho del otro y respira ah\xed."],t.s)
A.jw=s(["Desde la valla, a {0}: \xab\xa1Cadera! \xa1Saca la cadera!\xbb","El profesor de {0} pide calma con la mano abierta.","Un compa\xf1ero de {0} canta el tiempo que queda."],t.s)
A.eq=s(["Medio pabell\xf3n pide dos puntos. El \xe1rbitro ni levanta la mano.","Los del equipo golpean la valla. El \xe1rbitro les pide que bajen la voz."],t.s)
A.eJ=s(["Iguales a puntos. Las ventajas son de {0}."],t.s)
A.i6=s(["{0} engancha la pierna, corre el pie y {1} cae sentado. Dos.","Derribo de {0} agarrando solapa y pantal\xf3n. Dos.","{0} le arrastra por la manga y se le sube a la espalda del kimono. Dos por el derribo."],t.s)
A.eL=s(["{0} se sienta, engancha y le da la vuelta en el mismo viaje. Dos.","{0} tira a guardia y {1} acaba debajo sin saber c\xf3mo. Dos."],t.s)
A.eC=s(["{0} clava la rodilla, saca el pie y se queda al costado. Tres.","Toreo de {0}. {1} gira tarde. Tres segundos y tres puntos.","{0} le dobla sobre s\xed mismo y pasa por encima. Tres.","{0} aplasta la media guardia con el hombro en la cara de {1}. Pasa. Tres."],t.s)
A.eH=s(["Raspado de tijera de {0}. {1} se ve mirando el techo. Dos.","{0} tira de la solapa, empuja con el gancho y sube. Dos.","De la Riva de {0}. {1} cae hacia atr\xe1s. Dos."],t.s)
A.i_=s(["{0} desliza la rodilla por la barriga y monta. Cuatro.","{0} intenta girar y le regala la montada a {1}. Cuatro."],t.s)
A.k9=s(["{0} mete el segundo gancho. Espalda. Cuatro.","{0} se protege el cuello y {1} le coge la espalda entera. Cuatro."],t.s)
A.f3=s(["Rodilla en la barriga. {0} resopla y {1} suma dos.","{0} se levanta sobre una rodilla, la clava y espera. Dos."],t.s)
A.fN=s(["{0} mete los cuatro dedos hasta la etiqueta. La otra mano la cierra {1} con su propio cuello. Palmea.","Arco y flecha de {0}. La solapa se tensa y {1} golpea tres veces el tatami.","Con la solapa de {0}, por detr\xe1s de la nuca de {1}. {2} solo tiene que esperar."],t.s)
A.d8=s(["{0} gira la cadera y se queda con el brazo. {1} palmea antes de que lo estire.","Desde la guardia, {0} pasa la pierna por delante de la cara. Brazo recto. Se acab\xf3."],t.s)
A.i3=s(["Hay veinte minutos. Agua, licra seca y a o\xedr al siguiente calentar."],t.s)
A.c0=s(["Buscas la espalda o los pies. Con sudor no hay de d\xf3nde agarrarse dos veces."],t.s)
A.l0=s(["Le dejas que se meta en tus piernas. Sabes salir; conf\xedas en eso."],t.s)
A.lv=s(["Peso arriba y codos pegados. Solo vale si vas por delante."],t.s)
A.kD=s(["Palmada y pu\xf1o. Los primeros minutos no punt\xfaan: aqu\xed se viene a rendir.","El \xe1rbitro repasa las u\xf1as y baja el brazo."],t.s)
A.hH=s(["Pelea por la nuca. {0} tira, {1} empuja.","{0} entra a una pierna y se le escurre: sudan los dos.","{0} se sienta y avanza a saltitos hacia los pies de {1}.","{0} le corta el agarre de la mu\xf1eca a {1} y le ense\xf1a la otra.","{0} busca el brazo por dentro. {1} se lo cambia por el suyo.","Arrastre de brazo de {0}. {1} gira a tiempo y se queda de frente.","{0} amaga la guillotina para que {1} saque la cabeza."],t.s)
A.f9=s(["{0} alarga el pie un palmo de m\xe1s y {1} se queda con el tal\xf3n.","{0} deja la cabeza fuera al entrar. {1} la abraza.","{0} quiere pasar deprisa y {1} le enreda las piernas."],t.s)
A.c8=s(["Las cuatro piernas enredadas. Ninguno ense\xf1a el tal\xf3n.","{0} le pesa en la cadera y espera a que {1} se canse de empujar.","{0} va soltando los dedos de {1} uno a uno.","{0} cierra el tri\xe1ngulo con las piernas en la cintura. {1} mira el reloj.","{0} mete la mariposa y levanta a {1} medio palmo. No llega."],t.s)
A.j0=s(["{0} se levanta con las manos en el tapiz y {1} le deja ir.","Fuera del c\xedrculo. De pie, en el centro."],t.s)
A.ec=s(["{0} tiene las manos en las rodillas un segundo. {1} lo ha visto.","A {0} le resbala todo. Ya no aprieta."],t.s)
A.cn=s(["Desde el borde, a {0}: \xab\xa1Esconde el tal\xf3n!\xbb","A {0} le cantan el tiempo que queda. No mira.","El entrenador de {0} habla tan bajo que se callan todos para o\xedrle."],t.s)
A.dn=s(["Silencio de biblioteca. Se oye la licra.","La grada se levanta para ver el nudo de piernas."],t.s)
A.kg=s(["Nadie ha podido con el otro. El \xe1rbitro levanta la mano de {0}, que atac\xf3 m\xe1s."],t.s)
A.fi=s(["{0} cambia de una pierna a las dos y {1} cae sentado. Dos.","{0} le tira de la nuca, se abre y se lo lleva al tapiz. Dos.","Barrido por fuera de {0} con la cintura cogida. Dos."],t.s)
A.jN=s(["{0} lo tumba y cae ya al costado. Cuatro de golpe.","{0} no llega a poner las piernas delante. Derribo y pase de {1}: cuatro."],t.s)
A.cX=s(["{0} le junta las rodillas y pasa por fuera. Tres.","Presi\xf3n de {0}, cabeza en el pecho. {1} cede y pasa. Tres.","{0} sale del nudo de piernas por el lado bueno. Tres."],t.s)
A.eg=s(["Mariposa de {0}: gancho, cabeza y {1} para el otro lado. Dos.","{0} se levanta con el pie de {1} bajo el brazo. Dos.","{0} rueda por debajo y sale encima. Dos."],t.s)
A.ft=s(["{0} mete los dos ganchos. {1} se agarra las manos delante del cuello. Tres.","{0} se gira para escapar y ese era el plan de {1}. Espalda. Tres."],t.s)
A.iy=s(["{0} monta y sube las rodillas hasta las axilas. Dos.","{0} pasa una pierna por encima como quien salta una valla. Montada. Dos."],t.s)
A.iX=s(["{0} esconde la mano detr\xe1s de la nuca y aprieta. {1} palmea en el brazo.","Antebrazo bajo la barbilla. {0} no tiene prisa. {1} se rinde.","Primero una mano, luego la otra. {0} acaba el matale\xf3n y {1} golpea el tapiz."],t.s)
A.eY=s(["{0} atrapa el tal\xf3n y {1} palmea antes de que gire. Sabe lo que viene.","Rodilla atrapada, tal\xf3n a la vista. {0} gira un dedo y se acab\xf3."],t.s)
A.et=s(["{0} entra con la cabeza por fuera. {1} cierra los brazos y se deja caer. Palmada.","Guillotina de pie de {0}. {1} aguanta cuatro segundos."],t.s)
A.jX=s(["Sin marcador en la pared. Los jueces se sientan y {0} ya est\xe1 mirando los pies de {1}.","El \xe1rbitro los junta en el centro. Aqu\xed nadie va a contar puntos."],t.s)
A.dU=s(["{0} cambia de una pierna a las dos y {1} cae sentado.","{0} le tira de la nuca, se abre y se lo lleva al tapiz.","Barrido por fuera de {0} con la cintura cogida. {1} cae de costado."],t.s)
A.kb=s(["{0} lo tumba y cae ya al costado. {1} no ha tenido tiempo de meter las piernas.","Derribo de {0} y las piernas de {1} ya han quedado atr\xe1s."],t.s)
A.iL=s(["{0} le junta las rodillas y pasa por fuera.","Presi\xf3n de {0}, cabeza en el pecho. {1} cede y pasa.","{0} sale del nudo de piernas por el lado bueno. Un juez apunta algo."],t.s)
A.dv=s(["Mariposa de {0}: gancho, cabeza y {1} para el otro lado.","{0} se levanta con el pie de {1} bajo el brazo.","{0} rueda por debajo y sale encima."],t.s)
A.ee=s(["{0} mete los dos ganchos. {1} se agarra las manos delante del cuello.","{0} se gira para escapar y ese era el plan de {1}. Espalda."],t.s)
A.iW=s(["{0} monta y sube las rodillas hasta las axilas.","{0} pasa una pierna por encima como quien salta una valla. Montada."],t.s)
A.ha=s(["Hay veinte minutos. Agua y a mover los tobillos en c\xedrculos."],t.s)
A.da=s(["Entras a todo: pies, cuello, brazos. Lo que no cierres te lo devuelven."],t.s)
A.bW=s(["Que ataque \xe9l y se deje algo. El juez apunta qui\xe9n lo busca."],t.s)
A.fq=s(["Aqu\xed nadie va por delante. Cierras los codos y poco m\xe1s."],t.s)
A.ju=s(["Quince minutos, sin marcador. Os dais la mano.","Solo hay una forma de acabar esto deprisa. El \xe1rbitro da la se\xf1al."],t.s)
A.eG=s(["{0} se sienta sin m\xe1s. Aqu\xed nadie resta por eso.","{0} ofrece el pie de cebo. {1} lo mira y no lo coge.","Los dos de rodillas, a un palmo. Alguien tiene que moverse.","{0} rueda por debajo buscando la rodilla. {1} se sienta encima.","{0} limpia el agarre del tobillo como quien se sacude el polvo.","{0} mete la mano hacia el cuello. {1} se la aparta con dos dedos.","Nada, y nada otra vez. Los dos saben que solo hace falta un error."],t.s)
A.iw=s(["{0} se lanza al pie y deja el suyo. {1} es m\xe1s r\xe1pido.","{0} aprieta donde no es. {1} se sale y ya est\xe1 atacando.","{0} suelta para cambiar de agarre. Ese medio segundo es de {1}."],t.s)
A.km=s(["{0} gira sobre el hombro para salvar la rodilla. {1} gira con \xe9l.","{0} tiene medio brazo dentro. {1} lo sujeta con las dos manos.","{0} cambia del pie al cuello, y del cuello al brazo. {1} va llegando a todo.","{0} pega el codo a las costillas y cierra los ojos.","{0} estira y {1} pone el pulgar arriba para el \xe1rbitro: sigue."],t.s)
A.dP=s(["{0} se levanta de un tir\xf3n y sale del enredo.","Se separan solos. Nadie los ha mandado levantar."],t.s)
A.fX=s(["A {0} le tiemblan los brazos de tanto apretar para nada.","{0} se tumba un momento boca arriba, como en la playa."],t.s)
A.co=s(["Desde la esquina de {0}: \xab\xa1Term\xednalo! \xa1Aqu\xed no hay puntos!\xbb","A {0} le piden que respire y cierre la rodilla."],t.s)
A.kh=s(["Alguien en la grada grita el nombre de la llave antes de que salga.","Se apaga la m\xfasica. Quieren o\xedr la palmada."],t.s)
A.hU=s(["Quince minutos y nadie se rinde. El juez dice que lo busc\xf3 m\xe1s {0}."],t.s)
A.hA=s(["{0} se lo lleva al suelo. No suma nada, pero elige c\xf3mo cae.","Derribo limpio de {0}. En otro sitio ser\xedan dos."],t.s)
A.i9=s(["{0} se cuela entre las piernas y se queda con una. Ya hay peligro.","{0} rueda, engancha y aparece con el pie de {1} en el pecho.","{0} encierra la rodilla de {1} con las suyas."],t.s)
A.kU=s(["{0} pasa al costado y no celebra: le falta lo importante.","{0} aplasta las piernas hacia un lado y busca el brazo de lejos."],t.s)
A.cB=s(["{0} en la espalda. Aqu\xed no dan puntos: va directo a por el cuello.","Dos ganchos y el pecho pegado. {0} empieza la pelea de manos."],t.s)
A.fE=s(["{0} esconde el pie bajo la axila y gira. {1} no espera a sentir dolor.","{0} rueda para escapar y {1} ya hab\xeda contado con la vuelta. Palmada.","Tal\xf3n por dentro de {0}. Tres palmadas muy r\xe1pidas."],t.s)
A.cC=s(["{0} gana la pelea de manos y cierra. {1} palmea en su propia pierna.","El brazo entra por fin. Lo que queda son tres segundos."],t.s)
A.ib=s(["{0} separa las manos de {1} a tirones. El brazo sale recto.","Kimura de {0}. Le lleva la mano a la espalda y {1} se rinde de palabra."],t.s)
A.jx=s(["{0} encuentra el cuello en el cambio y cierra sin guardia ni nada. Palmada.","Codo alto, mu\xf1eca dentro. {0} aguanta por orgullo dos segundos m\xe1s."],t.s)
A.kC=s(["Hay veinte minutos. Hielo en los p\xf3mulos, que las palmas tambi\xe9n dejan marca."],t.s)
A.jK=s(["Al suelo y palmas para que abra. \xc9l tambi\xe9n tiene manos."],t.s)
A.c2=s(["Que se lance \xe9l. Desde abajo, cada palma es un brazo suelto."],t.s)
A.hD=s(["Aqu\xed no hay ventaja que guardar. Te pegas a \xe9l y respiras."],t.s)
A.dS=s(["Manos abiertas. El \xe1rbitro las comprueba y da la se\xf1al.","De pie no se puede pegar. En el suelo, con la palma. Empieza."],t.s)
A.id=s(["De pie, los dos con prisa por ir abajo. {0} tira de la nuca.","{0} se tira a la pierna y {1} le aplasta la cara contra el tapiz.","{0} se sienta. {1} no tiene ganas de entrar en ese l\xedo.","{0} baja la cabeza y {1} no llega a la cintura.","El \xe1rbitro les recuerda que de pie, nada de manos.","{0} engancha el tobillo y {1} se suelta a saltos.","Los dos con el protector fuera de la boca, cogiendo aire."],t.s)
A.k7=s(["{0} levanta el brazo para pegar y {1} se lo queda.","{0} entra a por el pie y se lleva una palma en la oreja. {1} aprovecha.","{0} se incorpora demasiado. {1} le empuja y sale encima."],t.s)
A.f2=s(["{0} abraza la cabeza de {1} para que no tenga sitio para soltar la mano.","{0} pone la palma en la cara de {1} y empuja. Es legal y es feo.","{0} busca el pie mientras se tapa con el otro brazo.","{0} suelta dos palmas para que {1} suba las manos. Quiere el cuello.","{0} responde desde abajo con la mano abierta. Suena m\xe1s de lo que duele."],t.s)
A.d3=s(["{0} se escapa y se pone de pie. Se acabaron las palmas por ahora.","El \xe1rbitro los trae al centro. De pie otra vez."],t.s)
A.cx=s(["{0} pega ya sin levantar el codo.","A {0} se le ven los cinco dedos marcados en la cara."],t.s)
A.fx=s(["Desde la esquina de {0}: \xab\xa1Palma y pasa! \xa1Palma y pasa!\xbb","A {0} le gritan que no deje el brazo colgando."],t.s)
A.d2=s(["Cada palmada levanta a la primera fila.","Risas nerviosas en la grada. Suena a bofetada de comedor."],t.s)
A.kj=s(["Ni en la pr\xf3rroga se separan. El \xe1rbitro se queda con {0}."],t.s)
A.eP=s(["{0} se lo lleva abajo. Ahora s\xed valen las manos.","Derribo de {0} y la palma abierta antes de caer del todo."],t.s)
A.fR=s(["{0} se incorpora y suelta tres palmas. {1} abre los codos.","Izquierda, derecha, izquierda. {0} con la mano abierta y {1} encogido.","{0} pega en la oreja con la palma hueca. {1} sacude la cabeza."],t.s)
A.hO=s(["Palma, palma y pase. {0} se tapaba la cara.","{0} pasa al costado y deja el antebrazo sobre el cuello."],t.s)
A.d1=s(["{0} se gira para no comerse m\xe1s palmas y le da la espalda a {1}.","{0} en la espalda. Alterna palma y b\xfasqueda del cuello."],t.s)
A.hl=s(["{0} encadena ocho palmas y {1} deja de responder. El \xe1rbitro se mete.","{0} se cubre y no se mueve. {1} sigue hasta que le apartan."],t.s)
A.ch=s(["{0} aguanta dos palmas a cambio del pie. Sale ganando: {1} se rinde.","{0} se levant\xf3 para pegar y dej\xf3 el tal\xf3n. {1} lo gira. Se acab\xf3."],t.s)
A.jM=s(["{0} sube las manos por las palmas y {1} mete el brazo por debajo. Palmada, esta de rendirse.","Tri\xe1ngulo de {0} desde abajo. {1} le pega dos veces y luego toca."],t.s)
A.kF=s(["Hay veinte minutos. Agua, los tirantes de la malla bajados y las botas flojas."],t.s)
A.j_=s(["Entras a las piernas una y otra vez. Si te aplasta, te quedas debajo."],t.s)
A.hY=s(["Cadera atr\xe1s y a su espalda en cuanto falle. El \xe1rbitro pide que ataques."],t.s)
A.cR=s(["Manos, borde del c\xedrculo y reloj. Solo vale si vas por delante."],t.s)
A.ca=s(["Pa\xf1uelo en la malla, mano al rival, mano al \xe1rbitro. Silbato.","Rojo y azul en el centro del c\xedrculo. Las frentes ya se tocan."],t.s)
A.iB=s(["Pelea de manos. {0} le da en la nuca y {1} ni baja la cabeza.","{0} entra a una pierna y {1} le deja caer la cadera encima.","{0} tiene el tobillo. {1} salta a la pata coja hasta el borde y se libra.","Amago de {0}. {1} cambia el pie adelantado y ya no hay entrada.","{0} empuja con la cabeza en la sien de {1}. Las botas chirr\xedan.","Cruce de brazos en la cintura. Nadie se atreve a levantar al otro.","{0} busca el tobillo desde lejos y se queda con el aire."],t.s)
A.i1=s(["{0} entra con la cabeza baja. {1} se la aplasta y le rodea.","{0} tarda en recuperar la postura. {1} ya est\xe1 en su pierna.","{0} tira demasiado de la nuca y {1} se le mete por debajo."],t.s)
A.lw=s(["{0} abierto en cruz, barriga al tapiz. {1} no encuentra el agarre.","{0} busca los tobillos para el candado. {1} los separa.","{0} cierra las manos en la cintura y aprieta las costillas.","{0} levanta la cabeza para mirar al \xe1rbitro. Quiere que los pongan de pie."],t.s)
A.eb=s(["Silbato. Sin acci\xf3n abajo, de pie los dos.","El \xe1rbitro los levanta. {0} se sube la malla."],t.s)
A.cb=s(["Pasividad de {0}. El \xe1rbitro le ense\xf1a el pu\xf1o y se\xf1ala el reloj.","Aviso para {0}: treinta segundos para marcar. No llega.","Aviso para {0} por agarrar los dedos del otro."],t.s)
A.hN=s(["Diez de diferencia. Superioridad t\xe9cnica de {0}, sin necesidad de reloj."],t.s)
A.ie=s(["Treinta segundos de descanso. Toalla en la cara, agua que no se traga.","Fin del primer periodo. Los entrenadores hablan los dos a la vez."],t.s)
A.lb=s(["{0} apoya la frente en el hombro del otro para respirar.","Las piernas de {0} llegan un segundo despu\xe9s que la idea."],t.s)
A.h2=s(["Desde la silla de {0}: \xab\xa1Mu\xe9vele la cabeza y entra!\xbb","El entrenador de {0} lanza el cubo de goma: quiere revisi\xf3n de v\xeddeo."],t.s)
A.jE=s(["Banderas y bocinas. Media grada ha venido por el tapiz de al lado.","Un grupo canta el nombre de su pueblo, no el del luchador."],t.s)
A.kZ=s(["No hay puntos que los separen. La mano que sube es la de {0}."],t.s)
A.ij=s(["{0} levanta la pierna de {1} hasta la axila y le corre el pie de apoyo. Dos.","Una pierna, cambio de lado y {0} detr\xe1s. Dos.","{0} llega al tobillo desde lejos y ya no lo suelta. Dos."],t.s)
A.h1=s(["{0} entra a las dos y atraviesa a {1}. Dos.","Amago arriba, dos piernas abajo. {0} cae sentado y {1} le sigue. Dos."],t.s)
A.eM=s(["{0} empuja, {1} pisa la zona roja y luego fuera. Uno.","Con la pierna cogida, {0} lo lleva saltando hasta sacarlo. Uno."],t.s)
A.jR=s(["{0} aprieta la cintura y rueda con {1} encima. Dos m\xe1s.","Volteo de {0}. A {1} le asoman los hombros al tapiz un instante. Dos.","{0} cruza los tobillos de {1} y gira. Dos."],t.s)
A.hu=s(["Candado de tobillos de {0}: una vuelta, otra. Cuatro.","{0} no para de rodar y {1} no encuentra el suelo. Cuatro."],t.s)
A.cL=s(["{0} se carga a {1} a los hombros como un saco y lo tumba de espaldas. Cuatro.","Cadera de {0}. Los pies de {1} pasan por encima de su cabeza. Cuatro."],t.s)
A.kk=s(["Los dos hombros de {0} en el tapiz. El \xe1rbitro golpea con la mano. Tocado.","{0} aguanta el puente hasta que el cuello cede. Tocado de {1}."],t.s)
A.jQ=s(["Hay veinte minutos. Agua, la malla bajada hasta la cintura y alguien que te suelte el cuello."],t.s)
A.cu=s(["Brazos por dentro y empujas. Para levantar hay que acercarse."],t.s)
A.fb=s(["Pecho pesado y que empuje \xe9l. Si te marcan pasivo, al suelo."],t.s)
A.ku=s(["Le cierras los brazos y le llevas al centro. Solo vale si vas por delante."],t.s)
A.cN=s(["Pecho contra pecho desde el primer silbato.","Mano al rival. De cintura para abajo no existe nada."],t.s)
A.dh=s(["{0} mete un brazo por dentro. {1} se lo saca con el codo.","Frente con frente, empujando. No se mueve nadie y sudan los dos.","{0} busca cerrar las manos en la espalda. Le faltan dos dedos.","{0} tira del brazo para pasar detr\xe1s y {1} gira con \xe9l.","{0} baja la cadera justo cuando {1} iba a levantarlo.","Agarre de cabeza y brazo. {0} lo piensa. {1} tambi\xe9n.","Los brazos por dentro, ahora de {0}, ahora de {1}."],t.s)
A.bJ=s(["{0} se echa encima con todo y {1} se arquea hacia atr\xe1s.","{0} deja un brazo tonto por fuera. {1} se lo lleva a la espalda.","{0} cierra las manos altas y {1} gira por debajo."],t.s)
A.fP=s(["{0} pegado al tapiz como una alfombra. {1} intenta despegarlo.","{0} le mete los brazos bajo la cintura para el levantamiento. {1} se arrastra al borde.","{0} levanta la cadera de {1} un palmo y se le vuelve a caer.","{0} abre los codos y aguanta. Le quedan pocos segundos abajo."],t.s)
A.kc=s(["Silbato y de pie. {0} suelta el aire que llevaba guardado.","Otra vez pecho con pecho en el centro."],t.s)
A.ey=s(["Ocho de diferencia. Superioridad t\xe9cnica para {0}."],t.s)
A.cp=s(["Treinta segundos. Toalla, agua y dos manos que te sacuden los hombros.","Fin del primer periodo. Los dos se van a la silla sin sentarse."],t.s)
A.de=s(["A {0} se le caen los brazos al separarse.","{0} tiene el cuello rojo de cargar con el otro."],t.s)
A.lp=s(["Desde la silla de {0}: \xab\xa1Por dentro! \xa1Los brazos por dentro!\xbb","El entrenador de {0} se abraza a s\xed mismo y se arquea. Quiere el suplex."],t.s)
A.bM=s(["La grada sopla con ellos cada vez que uno levanta al otro.","Un viejo con las orejas rotas asiente en la primera fila."],t.s)
A.h_=s(["Ni un punto que los separe. El \xe1rbitro levanta la mano de {0}."],t.s)
A.lF=s(["{0} cierra las manos en la espalda y {1} se va hacia atr\xe1s. Dos.","Tir\xf3n de brazo, {0} detr\xe1s y {1} al tapiz. Dos.","{0} aprieta la cintura y {1} se dobla. Dos."],t.s)
A.kL=s(["{0} empuja con el pecho y {1} se queda sin tapiz. Uno.","Un paso, otro, otro. {0} fuera. Uno para {1}."],t.s)
A.hg=s(["El \xe1rbitro se\xf1ala a {0}: pasivo. Punto para {1}.","{0} no abre los brazos ni para empujar. Pasividad y uno para {1}."],t.s)
A.e_=s(["{0} cierra la cintura, puentea y pasa a {1} por encima. Dos.","Volteo de {0}. Los hombros de {1} rozan el tapiz. Dos.","{0} aprieta hasta que {1} suelta el aire, y entonces gira. Dos."],t.s)
A.cY=s(["{0} se arquea y {1} describe un arco entero. Cuatro.","Suplex de {0}. El tapiz tiembla. Cuatro."],t.s)
A.kx=s(["{0} lo levanta del suelo, lo sostiene y lo lanza por encima. Cinco.","Los pies de {0} pasan por donde estaba la cabeza de {1}. Gran amplitud: cinco."],t.s)
A.lz=s(["{0} cae encima, pecho contra pecho, y los hombros de {1} no se levantan. Tocado.","El \xe1rbitro mete la cara a ras de tapiz y golpea. Tocado de {0}."],t.s)
A.bR=s(["Hay veinte minutos. Agua, el protector de orejas al cuello y los apuntes cerrados."],t.s)
A.jH=s(["Derribar, soltar y volver a derribar. Cada escape es un punto suyo."],t.s)
A.kS=s(["Que entre \xe9l. Por quedarte quieto te cantan pasividad."],t.s)
A.fH=s(["Si est\xe1s arriba, no le dejes levantarse. Solo vale si vas por delante."],t.s)
A.lL=s(["La banda de la facultad deja de tocar. Mano, silbato, periodo uno.","Tobillera verde, tobillera roja. El \xe1rbitro baja el brazo."],t.s)
A.ce=s(["{0} tira de la nuca y {1} le aparta el protector de orejas de un manotazo.","{0} entra a la pierna y acaba en un l\xedo de rodillas del que no sale nada.","{0} se queda en el borde del c\xedrculo grande. El \xe1rbitro le hace un gesto.","{0} amaga tres veces. A la cuarta, {1} tampoco se mueve.","Pelea de manos larga. Se oye a los dos banquillos enteros.","{0} le frena con la cadera y los dos vuelven a levantarse.","{0} tiene la pierna de {1} en alto. {2} se agarra a su cintura y se sale."],t.s)
A.cQ=s(["{0} entra desde muy lejos. {1} le pasa por encima.","{0} mira al banquillo un instante. {1} no mira a nadie.","{0} se levanta con los brazos sueltos y {1} se los recoge."],t.s)
A.i4=s(["{0} monta a {1} por detr\xe1s y le aplasta el tobillo. Corre el tiempo a favor.","{0} se pone a cuatro patas y prueba a levantarse. {1} le devuelve al tapiz.","{0} mete la pierna por dentro y cuelga todo el peso.","{0} pelea las mu\xf1ecas dedo a dedo. {1} aprieta m\xe1s.","{0} busca el medio nelson. {1} pega la oreja al tapiz."],t.s)
A.io=s(["Fuera del c\xedrculo. Vuelven al centro y {0} lo suelta: prefiere otro derribo.","El \xe1rbitro para por el protector de orejas. De pie."],t.s)
A.h4=s(["Pasividad de {0}. El \xe1rbitro cierra el pu\xf1o en alto.","Aviso para {0} por salirse del c\xedrculo cada vez que le aprietan.","Aviso para {0}: arriba y sin intentar nada."],t.s)
A.fk=s(["Quinto aviso de {0}. Descalificado. El banquillo tira las toallas al suelo."],t.s)
A.ck=s(["Quince de ventaja. Se acaba aqu\xed: superioridad t\xe9cnica de {0}."],t.s)
A.hX=s(["Cambio de periodo. Moneda al aire para elegir arriba o abajo.","Segundos fuera. Empieza otro periodo con uno a cuatro patas."],t.s)
A.dQ=s(["{0} se ajusta el protector de orejas sin que le haga falta.","{0} tarda en levantarse del tapiz y se coloca el protector."],t.s)
A.iY=s(["El banquillo entero de {0}: \xab\xa1Arriba! \xa1Arriba! \xa1Arriba!\xbb","El entrenador de {0}, de rodillas al borde del tapiz: \xab\xa1La mu\xf1eca!\xbb"],t.s)
A.cK=s(["Cuatro mil estudiantes en pie. La mitad tiene examen ma\xf1ana.","La banda del equipo de casa toca dos notas y se calla."],t.s)
A.e9=s(["Empate al final del tercer periodo. Muerte s\xfabita: el primero que marque."],t.s)
A.cq=s(["La muerte s\xfabita acaba sin puntos. Cuenta qui\xe9n ha mandado arriba m\xe1s tiempo: {0}."],t.s)
A.cZ=s(["{0} termina la pierna en el borde, con un pie dentro. Tres.","Entrada baja de {0}, giro por detr\xe1s. Tres.","{0} le baja la cabeza, le rodea y lo aplasta. Tres."],t.s)
A.la=s(["{0} se levanta, separa las manos y se da la vuelta. Uno.","{0} se sale por debajo del brazo. Uno."],t.s)
A.kV=s(["{0} estaba debajo y ya no. Dos.","{0} cambia la cadera de lado y aparece encima. Dos."],t.s)
A.f0=s(["Medio nelson de {0}. {1} aguanta de lado mientras el \xe1rbitro cuenta. Tres.","{0} inclina a {1} y lo deja ah\xed tres segundos. Tres."],t.s)
A.cr=s(["{0} lleva un minuto largo arriba. El reloj de control le da uno.","{0} no encuentra la salida y el tiempo es de {1}. Uno."],t.s)
A.ll=s(["{0} cierra la cuna y los hombros de {1} tocan. Palmada en el tapiz.","{0} mira el techo del gimnasio y oye la palmada del \xe1rbitro. Tocado."],t.s)
A.kO=s(["Hay veinte minutos. Agua, guantillas al aire y el cintur\xf3n doblado encima de la bolsa."],t.s)
A.lq=s(["Entras t\xfa primero. R\xe1pido y fuera, antes de que llegue lo suyo."],t.s)
A.cE=s(["Le dejas venir y marcas en su camino. Sin moverte mucho te avisan."],t.s)
A.cO=s(["Distancia larga y pies vivos. Solo vale si vas por delante."],t.s)
A.ld=s(["Saludo a la mesa, saludo al otro. Shobu hajime.","Los dos empiezan a botar antes de que el \xe1rbitro diga hajime."],t.s)
A.dZ=s(["{0} y {1} botan a dos metros. Nadie parpadea.","{0} entra con el pu\xf1o. Ninguna bandera se mueve.","Kiai de {0}. Los jueces no han visto lo mismo que \xe9l.","{0} avanza medio pie. {1} retrocede medio pie.","Se tiran a la vez y se cruzan sin tocarse. Yame.","{0} amaga con la mano adelantada y {1} no muerde.","{0} para la patada de {1} con el antebrazo y sale por el lado.","Una bandera sola en alto. No basta.","Se agarran un segundo. El \xe1rbitro dice yame y los separa."],t.s)
A.e6=s(["{0} arranca de lejos y {1} lo ve venir desde la salida.","{0} levanta la rodilla y deja el pecho abierto.","{0} marca corto y no sale a tiempo."],t.s)
A.fl=s(["Aviso para {0} por salirse del tatami.","Aviso para {0} por contacto excesivo. Aqu\xed se marca, no se rompe.","Aviso para {0} por rehuir el combate.","Aviso para {0} por agarrar y empujar."],t.s)
A.cj=s(["Hansoku para {0}. Se acabaron los avisos: descalificado."],t.s)
A.cA=s(["Ocho puntos de diferencia. Yame: gana {0} sin esperar al reloj."],t.s)
A.fr=s(["{0} bota m\xe1s bajo. Los talones ya tocan.","A {0} le tarda en volver la mano a la guardia."],t.s)
A.lH=s(["El entrenador de {0} levanta la tarjeta: quiere el v\xeddeo.","Desde la silla de {0}: \xab\xa1Tiempo, tiempo! \xa1D\xe9jale venir!\xbb"],t.s)
A.eI=s(["Grito de la grada y grito de {0}, los dos a la vez. Los jueces no hacen caso.","Se oyen los pies en el tatami y nada m\xe1s."],t.s)
A.c3=s(["Hantei. Los jueces levantan la bandera de {0}."],t.s)
A.e1=s(["Gyaku-zuki de {0} al cuerpo. Cuatro banderas. Yuko.","{0} estira la mano adelantada y ya est\xe1 fuera. Yuko.","Kizami-zuki de {0} a la cara, sin tocar casi. Yuko.","Dos metros en un parpadeo. {0} marca abajo. Yuko."],t.s)
A.fC=s(["{0} sale y {1} ya ten\xeda el pu\xf1o puesto. Yuko.","{0} cede un paso y contesta al pecho. Yuko.","Los dos a la vez, pero llega antes {0}. Yuko."],t.s)
A.kA=s(["Mawashi-geri de {0} al costado. Suena el karategi. Waza-ari.","{0} encuentra el hueco debajo del codo. Waza-ari."],t.s)
A.du=s(["Ura-mawashi de {0}. El pie se para a un dedo de la oreja. Ippon.","{0} sube la pierna por encima del hombro de {1}. Ippon, tres puntos."],t.s)
A.dw=s(["{0} barre, {1} cae y el pu\xf1o llega antes de que se d\xe9 cuenta. Ippon.","Ashi-barai de {0} y remate en el suelo. Ippon."],t.s)
A.eQ=s(["Salir al \xe1rea"],t.s)
A.eh=s(["Hay veinte minutos. Agua, peto aflojado y calcetines con sensor a buen recaudo."],t.s)
A.at=s(["gam-jeom"],t.s)
A.dX=s(["Pierna adelantada arriba y no la bajas. Si fallas, te caes."],t.s)
A.ek=s(["Que entre, y giro. Si retrocedes demasiado, sales del \xe1rea."],t.s)
A.bF=s(["Pegado a su peto, sin sitio para las piernas. Solo vale si vas por delante."],t.s)
A.jj=s(["Prueban los petos: pita el azul, pita el rojo. Shijak.","Charyeot, kyeongnye. Casco puesto. Shijak."],t.s)
A.cv=s(["{0} levanta la rodilla y la deja en el aire. {1} no baja los brazos.","Pie contra pie, a la pata coja los dos.","{0} toca el peto, pero el sensor no se entera.","{0} busca el casco y {1} aparta la cara un palmo.","{0} gira y {1} ya no estaba. La grada hace \xabuf\xbb.","Cuerpo a cuerpo. El \xe1rbitro dice kalyeo y los separa.","{0} frena la pierna de {1} con la suya. Suena a espinillera.","Doble de {0}. La primera, corta; la segunda, al brazo.","Los dos miran el marcador. No ha cambiado."],t.s)
A.dp=s(["{0} entra con la pierna baja y {1} le espera girando.","{0} falla y se queda de lado.","{0} tarda en recoger la pierna. {1} no."],t.s)
A.j9=s(["Gam-jeom para {0} por caerse.","Gam-jeom para {0}: los dos pies fuera del \xe1rea.","Gam-jeom para {0} por agarrar el peto.","Gam-jeom para {0}. Demasiado rato con la pierna en alto sin tirar."],t.s)
A.ew=s(["Son cinco gam-jeom en el mismo asalto: se lo lleva {0}."],t.s)
A.l4=s(["Quince de diferencia. Asalto cerrado para {0}."],t.s)
A.hi=s(["Asalto para {0}. Casco fuera, un minuto, casco dentro.","{0} se lleva el asalto. El marcador vuelve a cero y pesa menos."],t.s)
A.im=s(["{0} apoya el pie antes. Las patadas le salen a media altura.","{0} se tira de las espinilleras para ganar tres segundos."],t.s)
A.h0=s(["Desde la silla de {0}: \xab\xa1Pierna atr\xe1s! \xa1La de atr\xe1s!\xbb","El entrenador de {0} pide el v\xeddeo: dice que hubo casco."],t.s)
A.kJ=s(["Pita un peto y media grada se levanta a mirar cu\xe1l.","Tambores en la grada. Marcan el bote de los dos."],t.s)
A.cJ=s(["Asaltos iguales. Los jueces miran qui\xe9n atac\xf3 m\xe1s: {0}."],t.s)
A.fV=s(["Bandal chagi de {0}. Pita el peto. Dos.","{0} empuja con la pierna adelantada y el sensor canta. Dos.","Doble al costado de {0}. Con una bastaba. Dos.","{0} la mete por debajo del brazo de {1}. Dos."],t.s)
A.hJ=s(["{0} sube el pie sin moverse del sitio y roza el casco. Tres.","Naeryeo chagi de {0}: baja el tal\xf3n sobre el casco. Tres.","Amago al peto, patada al casco. {0} hab\xeda bajado el brazo. Tres."],t.s)
A.dF=s(["Pu\xf1o seco de {0} en el centro del peto. Uno.","De cerca, {0} mete el pu\xf1o y los jueces lo dan. Uno."],t.s)
A.d4=s(["Dwi chagi de {0}. {1} ven\xeda corriendo hacia ella. Cuatro.","{0} da la espalda un instante y la suelta. Cuatro."],t.s)
A.fL=s(["{0} gira entero y el tal\xf3n encuentra el casco. Seis. La grada, en pie.","Dwi huryeo de {0}. A {1} se le tuerce el casco. Seis."],t.s)
A.hG=s(["Subir a la plataforma"],t.s)
A.iU=s(["Hay veinte minutos. Agua, casco al suelo y alguien que te d\xe9 en los gemelos."],t.s)
A.K=s(["amonestaci\xf3n"],t.s)
A.L=s(["amonestaciones"],t.s)
A.dH=s(["Patada, y si te la cogen, pu\xf1os. Cuidado con el borde."],t.s)
A.dx=s(["Le esperas la pierna para tirarlo. Ocho segundos parado y te amonestan."],t.s)
A.js=s(["Centro de la plataforma y agarre r\xe1pido. Solo vale si vas por delante."],t.s)
A.lO=s(["Pu\xf1o en la palma, saludo a los cuatro lados. Detr\xe1s del borde no hay nada.","El \xe1rbitro central os toca los guantes. Kaishi."],t.s)
A.d0=s(["{0} mide el borde de reojo. A {1} le queda un metro.","Patada lateral de {0}. {1} la aparta con el guante.","{0} le coge la pierna y {1} baila a un pie hasta soltarse.","Se agarran por la cintura dos segundos. El \xe1rbitro los separa: ting.","{0} amaga el pu\xf1o para bajar a la cintura. {1} da un paso atr\xe1s.","Caen los dos a la vez. No hay puntos para nadie.","{0} esquiva por debajo y vuelve al centro.","Los dos golpean el casco del otro sin limpieza. Los jueces ni levantan la mano."],t.s)
A.j7=s(["{0} deja la pierna arriba un instante de m\xe1s. {1} se la queda.","{0} carga hacia el borde y {1} se aparta.","{0} entra a agarrar con las manos bajas."],t.s)
A.bH=s(["Amonestaci\xf3n para {0} por agarrar m\xe1s de la cuenta.","Amonestaci\xf3n para {0}: ocho segundos sin atacar.","Amonestaci\xf3n para {0} por dar la espalda."],t.s)
A.fB=s(["Demasiadas amonestaciones. {0} se quita el casco: descalificado."],t.s)
A.cW=s(["Doce de ventaja en el asalto. No hace falta otro: gana {0}."],t.s)
A.fw=s(["Asalto para {0}. Un minuto: agua, toalla y el casco otra vez.","Los jueces ense\xf1an el color de {0}. Asalto suyo."],t.s)
A.eR=s(["{0} camina hacia el centro en vez de correr.","A {0} se le quedan las patadas en la cadera."],t.s)
A.cg=s(["Desde abajo, a {0}: \xab\xa1C\xf3gele la pierna, c\xf3gela!\xbb","Al pie de la plataforma, el entrenador de {0} se\xf1ala el borde."],t.s)
A.jS=s(["Gong, tambor y una grada que grita a cada ca\xedda.","Los de la colchoneta de abajo ya estiran los brazos por si vuela alguien."],t.s)
A.jt=s(["Todo igual. Los jueces de l\xednea se quedan con {0}."],t.s)
A.k1=s(["Lateral de {0} al centro del peto. {1} retrocede tres pasos. Dos.","{0} gira la cadera y la espinilla llega a las costillas. Dos.","{0} chuta por debajo del codo. Dos."],t.s)
A.cz=s(["Patada baja de {0} al muslo. Uno.","{0} le castiga la pierna de apoyo. Uno."],t.s)
A.fs=s(["Directo de {0} al casco. Uno.","{0} mete el pu\xf1o entre los guantes y sale. Uno.","Pu\xf1o giratorio de {0}. Se ve venir y aun as\xed entra. Uno."],t.s)
A.fG=s(["{0} atrapa la patada, barre la otra pierna y sigue de pie. Dos.","Con el pie de {0} en el hombro, {1} camina hasta tumbarlo. Dos.","{0} levanta la pierna que le han regalado y {1} se va al suelo. Dos."],t.s)
A.iH=s(["{0} sube la pierna y el casco de {1} gira. Dos.","Patada alta de {0} al salir del agarre. Dos."],t.s)
A.c6=s(["{0} empuja, {1} busca suelo y no hay. Fuera de la plataforma. Dos.","Lateral de {0} en el borde. {1} cae a la colchoneta de abajo. Dos."],t.s)
A.dG=s(["Lateral de {0} a la boca del est\xf3mago. {1} se encoge en la plataforma. No sigue.","{0} entra corriendo y se come el tal\xf3n de {1}. Le cuentan hasta diez."],t.s)
A.V=s(["Salir al ring"],t.s)
A.jU=s(["Hay veinte minutos. Agua, vendas nuevas y la camiseta del color que te toque."],t.s)
A.ks=s(["Volumen. Los jueces cuentan lo que entra limpio, no lo que duele."],t.s)
A.kK=s(["Piernas y contra. Entra \xe9l, marcas t\xfa."],t.s)
A.dE=s(["Jab y a girar. Solo vale si vas por delante."],t.s)
A.hE=s(["Rojo y azul. Os toc\xe1is los guantes y suena la campana.","El \xe1rbitro mira las vendas, el bucal y la coquilla. \xa1Box!"],t.s)
A.kY=s(["{0} suelta el jab al aire para medir. {1} no se lo toma en serio.","{0} rueda por debajo de la derecha de {1} y sale por la otra cuerda.","Los dos en puntas. Mucho pie y poca mano.","{0} se queda corto por un guante.","Se agarran. El \xe1rbitro dice \xab\xa1break!\xbb y dan el paso atr\xe1s.","{0} tira tres. Las tres en los guantes de {1}.","{0} cambia de lado y {1} tiene que volver a empezar.","Doble amago de {0}. {1} se inclina atr\xe1s y sonr\xede."],t.s)
A.jL=s(["{0} baja la izquierda al volver. {1} ya hab\xeda visto eso.","{0} entra recto y {1} le espera con un paso al lado.","{0} carga la derecha. Se ve desde la \xfaltima fila."],t.s)
A.jg=s(["Amonestaci\xf3n para {0} por entrar con la cabeza.","Amonestaci\xf3n para {0} por agarrar.","Amonestaci\xf3n para {0}: golpe con el guante abierto."],t.s)
A.iq=s(["Tercera amonestaci\xf3n de {0}. Descalificado."],t.s)
A.kv=s(["Campana. Asalto para {0}.","Campana. Las tarjetas de los cinco jueces se inclinan por {0}."],t.s)
A.ez=s(["{0} pega y se queda mirando, en vez de salir.","A {0} le pesan los guantes de diez onzas como si fueran de veinte."],t.s)
A.lu=s(["Desde la esquina de {0}: \xab\xa1La izquierda por delante! \xa1Siempre la izquierda!\xbb","A {0} le hacen gestos de que no se pare a pelear."],t.s)
A.fh=s(["La grada corea cada golpe, entre o no.","Un entrenador de otro pa\xeds toma notas en una libreta."],t.s)
A.jG=s(["Los cinco jueces han votado. Tres para {0}, dos para el otro."],t.s)
A.jA=s(["{0} manda el jab por delante y {1} se lo encuentra al avanzar.","Jab de {0}. Otro. {1} parpadea en los dos.","La izquierda de {0} llega siempre un segundo antes."],t.s)
A.kW=s(["Derecha recta de {0}. A {1} se le va la cabeza atr\xe1s.","Uno, y el dos de {0} entra por el centro.","{0} mete el directo cuando {1} respiraba."],t.s)
A.eT=s(["Izquierda, derecha, izquierda de {0}. {1} solo para la primera.","{0} suelta tres y sale girando. Los jueces escriben."],t.s)
A.eN=s(["{0} se agacha y mete el gancho bajo el codo de {1}.","Gancho al costado de {0}. {1} suelta el aire."],t.s)
A.ds=s(["Derecha de {0} y a {1} se le doblan las piernas. El \xe1rbitro cuenta hasta ocho.","Cuenta de protecci\xf3n. {0} dice que est\xe1 bien. {1} espera en la esquina neutral."],t.s)
A.i5=s(["{0} se levanta a los nueve y el \xe1rbitro le mira los ojos. No sigue. Gana {1}.","Gancho corto de {0}. {1} cae de rodillas y ah\xed se queda."],t.s)
A.kB=s(["Hay veinte minutos. Agua, aceite en las piernas y las espinilleras a secar."],t.s)
A.dt=s(["Patada primero, pu\xf1os despu\xe9s. Pisas fuerte y que lo vean los jueces."],t.s)
A.er=s(["Le frenas la patada y devuelves la tuya. Una por una, ganas t\xfa."],t.s)
A.iG=s(["Agarras, controlas la nuca y caminas. Solo vale si vas por delante."],t.s)
A.iC=s(["Das la vuelta al ring con la mano en la cuerda de arriba. Fuera el mongkol.","Wai kru corto, que hoy hay prisa. Casco, peto y chok."],t.s)
A.jF=s(["{0} levanta la rodilla dos veces sin tirar. {1} no pica.","Teep de {0} al aire. {1} se hab\xeda ido.","{0} frena la patada con la espinilla. Suena seco.","Agarre largo. Los dos buscan la nuca y nadie pega.","La m\xfasica va subiendo y ellos siguen midi\xe9ndose.","{0} tira la patada y {1} la engancha con el brazo. Se suelta a tiempo.","{0} pega en la codera de {1}. Se queja la codera.","{0} se echa atr\xe1s un palmo y la patada alta pasa por delante de la cara."],t.s)
A.ir=s(["{0} patea sin preparar nada y {1} pisa hacia dentro.","{0} entra al agarre con la cabeza baja. Mala idea contra {1}.","{0} deja la pierna muerta un instante."],t.s)
A.lx=s(["Amonestaci\xf3n para {0} por agarrarse a las cuerdas.","Amonestaci\xf3n para {0}: golpe bajo. {1} pide un minuto.","Amonestaci\xf3n para {0} por no soltar cuando se lo dicen."],t.s)
A.l1=s(["Tercera amonestaci\xf3n. El \xe1rbitro se\xf1ala la esquina de {0}: descalificado."],t.s)
A.d_=s(["Asalto para {0}. Dos minutos... no, uno: aqu\xed todo va m\xe1s r\xe1pido.","Calla la m\xfasica. Asalto de {0}."],t.s)
A.kn=s(["{0} busca el agarre para descansar encima del otro.","Las patadas de {0} llegan, pero ya no suenan."],t.s)
A.hk=s(["Desde la esquina de {0}: \xab\xa1Oey!\xbb, cada vez que pega.","Al entrenador de {0} no le basta con una: ense\xf1a dos dedos."],t.s)
A.lg=s(["Media grada canta el \xaboey\xbb de una patada que no ha entrado.","Una bandera colgada de la barandilla y catorce personas debajo."],t.s)
A.bZ=s(["Muy justo. Los jueces dan m\xe1s valor a las patadas de {0}."],t.s)
A.fe=s(["Patada media de {0}. El peto no la para del todo.","{0} gira la cadera entera y a {1} se le mueven los pies del sitio.","Patada de {0}, y otra igual con la misma pierna.","{0} pisa fuera y le mete la espinilla en las costillas."],t.s)
A.dA=s(["{0} tira de la nuca y sube la rodilla al peto.","Dos rodillas cortas de {0}. {1} intenta pegarse para que no haya sitio.","{0} lo descoloca en el agarre y le encuentra el costado."],t.s)
A.cM=s(["Derecha de {0} por encima de la guardia.","{0} pega con las manos cuando {1} esperaba la pierna."],t.s)
A.iM=s(["{0} coge la patada, da un paso y le quita el otro pie. {1} al suelo.","Tir\xf3n en el agarre y {0} se cae solo. Los jueces lo apuntan a {1}."],t.s)
A.cT=s(["Codo de {0} al salir del agarre. La codera amortigua.","{0} mete el codo por el centro. Raro de ver con tanto casco."],t.s)
A.ep=s(["{0} amaga abajo y la sube al casco. La grada se levanta.","Patada alta de {0}. A {1} se le gira el casco."],t.s)
A.eV=s(["{0} encuentra el hueco por debajo del peto. {1} se dobla y el \xe1rbitro lo para."],t.s)
A.l2=s(["Hay veinte minutos. Agua, botines desatados y el pantal\xf3n largo remangado."],t.s)
A.fn=s(["Combinas manos y acabas con pierna. Hay que tirar seis patadas por asalto."],t.s)
A.e3=s(["Lateral por delante y que choque \xe9l. Las patadas hay que tirarlas igual."],t.s)
A.lj=s(["Piernas largas y girar. Solo vale si vas por delante."],t.s)
A.iF=s(["Pantal\xf3n largo, botines, casco. El \xe1rbitro avisa: nada por debajo de la cintura.","Choque de guantes. En la mesa ya cuentan patadas."],t.s)
A.fS=s(["{0} pone la pierna de lado y {1} no encuentra por d\xf3nde pasar.","Patada circular de {0} a los guantes. Cuenta para las seis, no para los jueces.","{0} amaga con la rodilla y {1} cruza los brazos sobre el cintur\xf3n.","El juez de patadas levanta la mano: a {0} le faltan dos.","{0} se ladea y la patada en giro de {1} pasa silbando.","Los dos de perfil, saltando sobre la punta. Parece esgrima.","{0} busca las manos y {1} le empuja con el pie en el est\xf3mago.","Separados por el \xe1rbitro. {0} se sube el pantal\xf3n."],t.s)
A.bT=s(["{0} gira para la patada y {1} se le mete dentro.","{0} recoge la pierna con los brazos abiertos.","{0} avanza sin tapar el costado. {1} lo estaba mirando."],t.s)
A.kQ=s(["Amonestaci\xf3n para {0}: patada por debajo de la cintura.","Amonestaci\xf3n para {0} por no llegar a las seis patadas.","Amonestaci\xf3n para {0} por agarrar la pierna."],t.s)
A.k3=s(["Otra amonestaci\xf3n de {0} y ya no quedan. Descalificado."],t.s)
A.hz=s(["Asalto para {0}, con las seis patadas cumplidas.","Campana. {0} se lleva el asalto y se va a la esquina soltando las piernas."],t.s)
A.lJ=s(["A {0} le cuesta ya subir la pierna de la cintura.","{0} tira las patadas que le faltan sin mirar d\xf3nde."],t.s)
A.dl=s(["Desde la esquina de {0}: \xab\xa1Cuatro! \xa1Te faltan dos!\xbb","A {0} le piden la lateral con la mano de canto."],t.s)
A.cs=s(["Aplausos para una patada en giro que no ha dado en nada.","La grada pregunta por las patadas que faltan. La mesa no contesta."],t.s)
A.h9=s(["Las tarjetas salen partidas. Se la lleva {0}."],t.s)
A.k4=s(["Lateral de {0}. {1} sale despedido hacia las cuerdas.","{0} estira la pierna de canto y se la clava en el est\xf3mago.","{0} salta un paso y mete la lateral entera."],t.s)
A.fF=s(["{0} baja la pierna y pega con la derecha en el mismo movimiento.","Pu\xf1o de {0} por fuera del guante.","{0} mete la mano de atr\xe1s cuando {1} miraba al pie."],t.s)
A.el=s(["Uno-dos y gancho de {0}. {1} se cubre y retrocede.","{0} encierra a {1} en la esquina y suelta cuatro."],t.s)
A.dR=s(["{0} sube el bot\xedn hasta el casco.","Gancho con la pierna de {0}: va, vuelve y encuentra la cabeza."],t.s)
A.bB=s(["Patada en giro de {0}. El tal\xf3n entra bajo las costillas.","{0} da la vuelta entera y esta s\xed llega."],t.s)
A.fW=s(["{0} cae sentado contra las cuerdas. Cuenta de ocho. {1} se va a la esquina neutral.","Mano y pierna de {0}, casi a la vez. El \xe1rbitro cuenta a {1}."],t.s)
A.bA=s(["{0} le mete la patada en la cabeza y {1} no oye la cuenta.","{0} intenta levantarse en el siete y se vuelve a sentar. Gana {1}."],t.s)
A.lC=s(["{0} toma el centro del ring y {1} gira por fuera, pegado a las cuerdas.","Se estudian. Dos amagos de hombro y ninguna mano.","{0} pasea el jab delante de la cara de {1}. Solo quiere que lo mire.","{0} pone el pie izquierdo por fuera del de {1}. Se pelea por esos cent\xedmetros.","{0} apoya la espalda en las cuerdas y deja que {1} se acerque.","Ritmo de asalto largo: nadie tiene prisa todav\xeda.","{0} golpea los guantes de {1} para ver c\xf3mo reacciona.","{0} balancea el tronco y no deja la cabeza quieta un segundo."],t.s)
A.fQ=s(["Jab de {0} a la nariz. {1} da un paso atr\xe1s y se la toca.","{0} esquiva hacia dentro y conecta el gancho corto a la sien.","Derecha recta de {0} por el medio de los guantes.","{0} le levanta la barbilla a {1} con un uppercut de los cortos.","Cruzado de {0} por encima del jab de {1}.","{0} mete la izquierda cuando {1} volv\xeda a la guardia.","{0} saca el gancho saliendo de las cuerdas. {1} no lo esperaba.","Volado de {0} que cae en la oreja de {1}."],t.s)
A.lo=s(["Uno-dos de {0} y gancho para cerrar. {1} se tapa tarde.","{0} trabaja en la corta: abajo, abajo, arriba.","{0} encierra a {1} en la esquina y le suelta seis manos.","Doble jab, derecha y paso al lado de {0}. De libro.","{0} encadena gancho y uppercut con la misma mano.","{0} pega, pivota y vuelve a pegar desde otro sitio.","R\xe1faga de {0} con {1} contra las cuerdas. El \xe1rbitro se acerca un paso.","{0} lanza cinco y entran tres. {1} aprieta el bucal."],t.s)
A.jz=s(["Gancho de {0} al h\xedgado. {1} baja el codo un segundo tarde.","{0} dobla las piernas y mete el directo al est\xf3mago.","{0} trabaja las costillas de {1} en la corta. Eso se cobra m\xe1s tarde.","Izquierda abajo de {0}. {1} suelta el aire entre los dientes.","Dos ganchos al costado de {0}, uno detr\xe1s de otro en el mismo sitio."],t.s)
A.cy=s(["{0} suelta la derecha y {1} rueda por debajo.","{0} pega en el hombro de {1}. Buena guardia.","{0} da un paso atr\xe1s y el gancho de {1} pasa de largo.","{0} para el jab con la palma y sale por la izquierda.","{0} persigue a {1} por el ring y siempre llega medio paso tarde.","{0} se echa atr\xe1s en las cuerdas y las tres manos de {1} dan en el aire.","{0} busca el uppercut y {1} le agarra los brazos.","{0} esconde la barbilla detr\xe1s del hombro. {1} no encuentra nada."],t.s)
A.fd=s(["Se cruzan en el centro del ring. Entran las dos izquierdas.","{0} pega y {1} devuelve antes de que baje la mano.","Medio minuto cabeza con cabeza, peg\xe1ndose en la corta.","Derecha de {0}, derecha de {1}. Los dos asienten."],t.s)
A.e0=s(["{0} no le deja salir de la esquina. Mano, mano, mano.","A {0} se le ha bajado la guardia y {1} pega donde quiere.","{0} lleva un minuto entero encima de {1}. Su esquina le grita que agarre.","{0} da vueltas al ring y {1} le corta el paso una y otra vez.","{0} tiene a {1} en las cuerdas y no deja de pegar. El \xe1rbitro mira muy de cerca.","{0} solo se cubre. {1} busca el hueco por arriba, por abajo, por el medio.","{0} no le deja ni un segundo a {1}, que mira de reojo el reloj del pabell\xf3n."],t.s)
A.fc=s(["Campana. {0} tarda un poco en encontrar su esquina.","{0} mete la \xfaltima del asalto justo con la campana.","Suenan las claquetas de los diez segundos y {0} aprieta.","{0} quiere que los jueces se queden con el \xfaltimo minuto.","\xdaltimos segundos. {0} suelta las manos hasta la campana."],t.s)
A.hZ=s(["Alguien grita el nombre de {0} y lo sigue media grada.","Las primeras filas mueven la cabeza a la vez que {0}.","Silbidos, y luego un aplauso largo para los dos.","La gente de las \xfaltimas filas ya est\xe1 de pie.","Un \xab\xa1oooh!\xbb que baja de arriba abajo por el pabell\xf3n."],t.s)
A.kp=s(["\xab\xa1Box!\xbb El \xe1rbitro da una palmada: quiere m\xe1s.","Cabeza con cabeza. El \xe1rbitro les pide cuidado a los dos.","Se agarran. \xab\xa1Break!\xbb El \xe1rbitro los separa y limpia los guantes de {0}.","{0} se cuelga del cuello de {1} para respirar. El \xe1rbitro los despega."],t.s)
A.dC=s(["A LA LONA! {0} encuentra la barbilla y {1} se sienta. Se levanta a la cuenta de ocho.","A LA LONA! {0} apoya un guante despu\xe9s del gancho de {1}. Ocho segundos y dice que sigue.","A LA LONA! La derecha de {0} le quita las piernas a {1}. Se agarra a la cuerda y se levanta en el siete."],t.s)
A.hn=s(["\xa1KO! {0} oye el diez desde el suelo. {1} ya est\xe1 subido a las cuerdas.","\xa1KO! {0} lo manda a la lona y {1} se levanta en el diez y medio."],t.s)
A.ip=s(["\xa1TKO! Tercera ca\xedda de {0} en el asalto. El \xe1rbitro abraza a {1} y se acaba."],t.s)
A.he=s(["{0} se lanza y {1} le espera con la derecha. Contra limpia.","{0} falla el gancho y {1} contesta con uno-dos.","{0} baja la izquierda. {1} llevaba un rato esper\xe1ndolo."],t.s)
A.hC=s(["\xa1KO! {0} entra a rematar y se encuentra el cruzado de {1}. Cae de cara."],t.s)
A.cU=s(["\xa1KO! Derecha de {0} por encima del jab. {1} cae hacia atr\xe1s, tieso.","\xa1KO! {0} mete el cruzado y {1} no ha visto la mano."],t.s)
A.j8=s(["\xa1KO! Gancho de izquierda de {0}, muy corto. {1} se apaga de pie.","\xa1KO! {0} gira el gancho y las cuerdas aguantan a {1} un segundo. Luego, la lona."],t.s)
A.dj=s(["\xa1KO! Uppercut de {0} entre los guantes. A {1} se le van los ojos al techo.","\xa1KO! {0} se agacha y se come el uppercut de {1}."],t.s)
A.hr=s(["\xa1KO! Gancho de {0} al h\xedgado. {1} hinca la rodilla y no puede respirar. Diez."],t.s)
A.bQ=s(["Si\xe9ntate. Agua. Este asalto, jab y piernas, nada m\xe1s.","Respira hondo. Quedan muchos asaltos y los quiero todos."],t.s)
A.fg=s(["\xa1Vas por detr\xe1s en las tarjetas! \xa1Ll\xe9valo a las cuerdas!","\xa1Corta el ring! \xa1No le persigas, c\xf3rtale el paso!"],t.s)
A.eD=s(["Manos altas y jab. No le regales la corta.","Lo tienes. Pega y agarra, pega y agarra.","Vas ganando. Que tire \xe9l la derecha loca."],t.s)
A.fz=s(["Baja la izquierda cuando vuelve del jab. Por ah\xed va la derecha.","Trabaja abajo. Con los codos tan altos, el h\xedgado est\xe1 solo."],t.s)
A.lk=s(["Los dos con las manos desnudas y el pie en la raya. Nadie las malgasta.","{0} abre y cierra los dedos. Los nudillos ya le duelen.","{0} tapa la frente: ah\xed se rompen las manos.","{0} mide con la izquierda. Sin guante, cabe por cualquier sitio.","Se mueven poco. En dos minutos no hay tiempo de pasear.","{0} busca la nuca con la mano abierta para pegar con la otra. {1} no se la da."],t.s)
A.i7=s(["Los nudillos de {0} en el p\xf3mulo de {1}. Suena a hueso.","Jab de {0}, seco. {1} se pasa la lengua por el labio.","{0} mete la derecha entre los antebrazos. Cabe justa.","Gancho corto de {0}. A {1} se le cierra un poco el ojo.","{0} agarra la nuca con una mano y pega con la otra. Aqu\xed vale.","Uppercut de {0} con el pu\xf1o desnudo. {1} aprieta los dientes."],t.s)
A.eE=s(["Izquierda, derecha y otra derecha de {0}. No hay guante que las pare.","{0} trabaja agarrado: tres cortas a la oreja de {1}.","{0} suelta cuatro. {1} para dos con los codos y las otras dos, no.","Uno-dos de {0}, y se mira la mano al acabar.","{0} lo lleva a las cuerdas y pega sin apretar del todo el pu\xf1o."],t.s)
A.iV=s(["{0} baja la mano a las costillas. Ah\xed no se rompe nada suyo.","Pu\xf1o de {0} al est\xf3mago. Sin guante, entra m\xe1s hondo.","Gancho de {0} al h\xedgado. {1} encoge el lado entero."],t.s)
A.jW=s(["{0} da en el codo de {1} y sacude la mano.","{0} baja la cabeza y {1} le pega en lo duro. Le duele m\xe1s a {2}.","{0} aparta la cara y el pu\xf1o de {1} le peina.","{0} se guarda la derecha un momento. Algo le molesta.","{0} se pega al pecho de {1} y no le deja sitio.","{0} tira largo y {1} ya estaba detr\xe1s de la raya."],t.s)
A.jy=s(["Se pegan los dos a la vez. Se oyen dos golpes secos.","{0} y {1} con la frente apoyada, pegando sin mirar.","Una de {0}, una de {1}. Los nudillos se van abriendo."],t.s)
A.em=s(["{0} encuentra la cara de {1} cada vez que tira. Suena feo.","{0} se agarra como puede y {1} pega por dentro del abrazo.","El m\xe9dico ya est\xe1 de pie junto al ring. {0} no afloja.","{0} pega y {1} ya no levanta las manos vendadas.","A {0} le ha salido un bulto en la frente y {1} sigue toc\xe1ndolo."],t.s)
A.fI=s(["{0} parpadea para quitarse la sangre del ojo. No hay guante con que secarse.","La camiseta del \xe1rbitro ya tiene sangre de {0}."],t.s)
A.jv=s(["Campana. {0} abre y cierra la mano camino del taburete.","{0} suelta tres seguidas antes de que suene.","Quedan diez segundos de los dos minutos. {0} no los regala.","{0} cierra el asalto con la mano que a\xfan le funciona."],t.s)
A.h8=s(["Silencio raro: todos est\xe1n mirando la ceja de {0}.","La gente cuenta los segundos en alto. Son pocos.","Se oye cada nudillo desde la fila veinte.","La primera fila se tapa la boca."],t.s)
A.kq=s(["Abrazo largo. El \xe1rbitro cuenta y los devuelve a la raya.","El \xe1rbitro mira las manos de {0} y las de {1}. Siguen."],t.s)
A.c1=s(["A LA LONA! Los nudillos de {0} encuentran el ment\xf3n y {1} se cae sentado. En pie a la cuenta de ocho.","A LA LONA! {0} toca el suelo con la mano vendada. Se levanta mirando a {1}."],t.s)
A.ii=s(["\xa1KO! Pu\xf1o desnudo de {0}. {1} no mueve ni un dedo en los diez segundos.","\xa1KO! {0} se pone de rodillas en el ocho y se vuelve a tumbar. Gana {1}."],t.s)
A.hV=s(["\xa1TKO! Tercera vez que {0} se cae. El \xe1rbitro no le deja volver a la raya."],t.s)
A.fu=s(["{0} entra con la mano larga y {1} le pega en el camino.","{0} se mira los nudillos un instante. {1} no espera."],t.s)
A.jY=s(["\xa1KO! {0} va a por todas y el pu\xf1o de {1} llega primero. Cae sin poner las manos."],t.s)
A.hF=s(["\xa1KO! Derecha desnuda de {0}. {1} se cae hacia delante.","\xa1KO! {0} cruza y a {1} se le apagan los ojos."],t.s)
A.f5=s(["\xa1KO! Gancho de {0} detr\xe1s de la oreja. {1} busca el suelo con las manos."],t.s)
A.ef=s(["\xa1KO! {0} le sube el pu\xf1o por el centro. Se oye en todo el recinto."],t.s)
A.k0=s(["\xa1KO! {0} hunde los nudillos en el h\xedgado. {1} se arrodilla y niega con la cabeza."],t.s)
A.ei=s(["Ens\xe9\xf1ame las manos. Bien. Respira. Al cuerpo un rato.","Agua. No aprietes el pu\xf1o hasta el final, que lo rompes."],t.s)
A.cH=s(["\xa1Son dos minutos! \xa1No esperes m\xe1s!","\xa1Al corte! \xa1Que lo pare el m\xe9dico si no lo paras t\xfa!"],t.s)
A.fj=s(["Vas por delante. Agarra la nuca y que pase el tiempo.","Guarda esa mano. Con la izquierda te sobra."],t.s)
A.lB=s(["Agacha la frente cuando le ves venir. P\xe9gale por debajo.","Se cubre con los codos abiertos. Por el medio cabes."],t.s)
A.hw=s(["{0} marca la patada baja sin tirarla. {1} levanta la rodilla por si acaso.","{0} toma el centro del ring y marca el paso con la pierna de delante.","Guardias altas los dos, codos cerrados, botando poco.","{0} toca con la pierna adelantada y vuelve. {1} hace lo mismo.","{0} cambia de guardia y {1} se queda un segundo sin saber a qu\xe9 pierna tirar.","{0} empuja con la frontal, nada m\xe1s que para ganar sitio."],t.s)
A.cV=s(["Derecha de {0} por el medio de la guardia de {1}.","{0} acaba el gancho y ya tiene la pierna cargada. {1} se come el gancho.","Patada alta de {0}. {1} la para con el guante y aun as\xed le mueve la cabeza.","Jab de {0} al salir de la distancia de patada.","{0} salta con la rodilla y roza la barbilla de {1}.","{0} mete el uppercut cuando {1} esperaba la pierna."],t.s)
A.lK=s(["Uno-dos, gancho al cuerpo y patada baja de {0}. A la holandesa.","{0} suelta las manos arriba y remata abajo con la espinilla.","{0} encadena cinco golpes y el quinto es una rodilla al est\xf3mago.","Izquierda de {0}, patada con la derecha. Se le ve el entrenamiento.","{0} lleva a {1} a la esquina con manos y lo castiga con la pierna al salir.","Tres directos seguidos de {0} y patada al costado. {1} pega la espalda a las cuerdas."],t.s)
A.fT=s(["Patada al h\xedgado de {0}. {1} aprieta los labios.","Gancho abajo de {0} en la corta.","Frontal de {0} al est\xf3mago y {1} se va tres pasos atr\xe1s.","{0} engancha un momento, sube la rodilla y suelta antes de que avisen."],t.s)
A.e7=s(["{0} esconde la patada baja detr\xe1s del gancho. {1} no la ve.","Dos seguidas de {0} a la pierna de delante. {1} la retira un palmo.","Patada baja de {0} al muslo. Se oye en la \xfaltima fila.","{0} patea por dentro y a {1} se le abre la postura.","Otra al mismo muslo. {0} no la frena a tiempo.","{0} pega en la pantorrilla. {1} cambia el peso de pierna."],t.s)
A.bS=s(["{0} levanta la rodilla y frena la patada baja de {1}. Le duele a {2}.","{0} tira la patada alta y {1} se inclina atr\xe1s.","Combinaci\xf3n entera de {0} a los guantes de {1}.","{0} aparta la frontal de {1} con la mano y sale por el lado.","{0} gira para el tal\xf3n y encuentra aire.","{0} se queda corto con la derecha y {1} le toca con el jab."],t.s)
A.l8=s(["Se quedan en el sitio y se pegan. Tres cada uno.","Patada de {0}, patada de {1}, a la misma altura.","{0} responde a cada mano de {1} con la pierna."],t.s)
A.hQ=s(["{0} lo empuja con la frontal y vuelve a empezar. {1} ya no contesta.","{0} se tapa la cabeza y le llueven las patadas abajo.","Diez golpes seguidos de {0}. El \xe1rbitro pide a {1} que se mueva.","{0} le cierra la salida con la pierna y castiga con las manos.","{0} alterna manos y piernas y {1} no sabe qu\xe9 tapar.","{0} contra las cuerdas, con los codos juntos. {1} busca el lado abierto."],t.s)
A.fA=s(["{0} tira la \xfaltima serie contra las cuerdas y suena la campana.","Campana. {0} levanta un guante por si los jueces dudaban.","Diez segundos. {0} tira todo lo que le queda del asalto.","{0} cierra el asalto con una rodilla en salto. La gente se levanta."],t.s)
A.bV=s(["Se oye la patada y, medio segundo despu\xe9s, a la gente.","La grada cuenta en alto los golpes de la serie.","Medio pabell\xf3n de pie y nadie se queja de no ver."],t.s)
A.il=s(["El \xe1rbitro corta el agarre y ense\xf1a dos dedos: a la pr\xf3xima, aviso.","\xab\xa1Fight!\xbb El \xe1rbitro no quiere ni un segundo parado.","{0} agarra para meter la rodilla y no suelta. El \xe1rbitro: una y fuera.","Se enganchan. Aqu\xed el agarre dura lo que tarda el \xe1rbitro en llegar."],t.s)
A.lt=s(["A LA LONA! Gancho de {0} y {1} se sienta. Cuenta de ocho.","A LA LONA! La patada de {0} le entra detr\xe1s del guante. {1} se levanta en el siete."],t.s)
A.lm=s(["\xa1KO! {0} lo tumba y {1} no se pone de pie antes del diez.","\xa1KO! Diez. {0} sigue mirando los focos. {1} se tapa la cara con los guantes."],t.s)
A.dT=s(["\xa1TKO! Tercera cuenta a {0} en el mismo asalto. El \xe1rbitro cruza los brazos."],t.s)
A.hs=s(["{0} patea con las manos bajas y {1} le mete la derecha.","{0} avanza recto. {1} le recibe con la rodilla."],t.s)
A.bL=s(["\xa1KO! {0} carga la patada y {1} llega antes con la mano. Cae con la pierna a\xfan en el aire."],t.s)
A.jc=s(["\xa1KO! {0} esconde la derecha detr\xe1s de la patada. {1} solo vio la pierna."],t.s)
A.dD=s(["\xa1KO! Gancho de izquierda de {0} al final de la serie. {1} cae de lado."],t.s)
A.cD=s(["\xa1KO! {0} se encoge esperando la rodilla y sube el uppercut de {1}."],t.s)
A.dN=s(["\xa1KO! Patada alta de {0}. {1} hab\xeda bajado la mano dos dedos.","\xa1KO! {0} la manda arriba despu\xe9s de seis abajo. {1} se tapaba el muslo."],t.s)
A.e5=s(["\xa1KO! Rodilla en salto de {0}. {1} ven\xeda de cara."],t.s)
A.k8=s(["\xa1KO! {0} hunde el gancho en el h\xedgado. {1} da un paso, dos, y se arrodilla. No llega a la cuenta."],t.s)
A.dM=s(["\xa1TKO! Otra patada baja de {0} y la pierna de {1} dice basta. No puede apoyarla."],t.s)
A.eZ=s(["Respira. Frontal y distancia, que no te encierre.","Agua. Este asalto, manos altas y patea solo cuando pares."],t.s)
A.lP=s(["\xa1Solo queda esto! \xa1Manos y acaba abajo!","\xa1A las cuerdas y no le dejes salir!"],t.s)
A.f4=s(["Lo llevas. Una patada y te vas. Una y te vas.","Guardia alta. Lo \xfanico que tiene es la patada a la cabeza."],t.s)
A.l6=s(["Carga el peso en la pierna de delante. P\xe9gale ah\xed hasta que cojee.","Baja la mano cuando patea. Contra de derecha."],t.s)
A.ig=s(["La m\xfasica va lenta y los dos caminan despacio, midiendo cada paso.","{0} levanta la pierna adelantada al ritmo del tambor. {1} no se f\xeda.","Teep de {0} para medir. {1} se limpia la huella del pie.","{0} asiente despu\xe9s de una patada parada. Como si no hubiera pasado nada.","Mucha calma. Los jueces ni se han movido de la silla.","{0} estira los brazos por delante y espera a que {1} entre al agarre."],t.s)
A.eS=s(["{0} mete el codo de dentro afuera. {1} parpadea.","Uno-dos de {0} al final de una patada. {1} a\xfan ten\xeda la pierna arriba.","Codo de {0} por encima de la guardia. {1} se toca la ceja.","Derecha de {0}, y detr\xe1s el codo. Solo entra la mano.","{0} sube la espinilla al cuello de {1}. La grada: \xab\xa1oey!\xbb","Gancho de {0} saliendo del agarre.","{0} salta con el codo hacia abajo y le encuentra la frente.","Teep de {0} a la cara. Es m\xe1s una ofensa que un golpe."],t.s)
A.le=s(["{0} pega dos manos, agarra la nuca y mete la rodilla.","Patada, patada, patada de {0}, todas con la izquierda. Los jueces cuentan.","{0} para la patada de {1} y devuelve dos.","Codo, giro y rodilla de {0} contra las cuerdas.","{0} coge la pierna de {1}, pega con la derecha y le barre. {2} al suelo, y {3} de pie."],t.s)
A.e8=s(["Patada media de {0}. La espinilla le deja la marca en las costillas a {1}.","Rodilla recta de {0} al est\xf3mago.","{0} patea en el brazo de {1}. Tambi\xe9n cuenta: ese brazo ya no sube igual.","{0} lo descoloca del cuello y le mete la rodilla en el costado.","Teep de {0} a la barriga. {1} rebota en las cuerdas."],t.s)
A.cd=s(["Patada baja de {0} al muslo. {1} hace como que no.","{0} le castiga la pierna de apoyo mientras patea.","{0} insiste en el mismo muslo. Se le est\xe1 poniendo morado."],t.s)
A.fU=s(["{0} levanta la espinilla y para la patada de {1}. Hueso con hueso.","{0} se echa atr\xe1s, la patada pasa, y sonr\xede.","{0} busca el codo y {1} le pega el cuerpo para quitarle el sitio.","{0} engancha la pierna de {1} y se la suelta con desprecio.","{0} frena a {1} con el pie en la cadera. No llega.","{0} entra a la nuca y {1} le mete el antebrazo en el cuello."],t.s)
A.lQ=s(["Patada por patada. Aqu\xed gana el que da la \xfaltima.","{0} pega, {1} espera y pega. Se turnan como si fuera una conversaci\xf3n.","La m\xfasica se acelera y ellos tambi\xe9n."],t.s)
A.ix=s(["Se agarran del cuello. {0} mete los codos por dentro y manda.","{0} tira de la nuca y sube la rodilla. Otra. Otra.","{0} gira en el agarre y {1} pierde el pie."],t.s)
A.k2=s(["{0} patea, y patea, y patea. {1} solo pone el brazo.","{0} busca las cuerdas para no caerse. {1} le sigue con el codo.","La esquina de {0} ya no grita. {1} sigue mandando en el agarre.","{0} le quita el equilibrio y le pega antes de que lo recupere.","{0} no suelta la nuca de {1}. Rodilla, rodilla, rodilla.","A {0} ya no le quedan brazos que poner. {1} sigue pateando."],t.s)
A.hm=s(["{0} acaba el asalto con dos rodillas y una reverencia corta.","Campana. Bandeja met\xe1lica al ring, agua y masaje para {0}.","{0} mira a los jueces despu\xe9s de la \xfaltima patada.","La m\xfasica llega arriba del todo. {0} no baja el ritmo."],t.s)
A.kE=s(["La grada marca cada patada de {0} con un grito corto.","Los m\xfasicos miran la pelea y tocan m\xe1s deprisa.","\xab\xa1Oey! \xa1Oey!\xbb Medio estadio cuenta las rodillas.","Un se\xf1or mayor en primera fila explica la pelea con las manos."],t.s)
A.ji=s(["El agarre se queda parado y el \xe1rbitro los separa con los dos brazos.","Caen los dos enredados. El \xe1rbitro se pone encima de {0} para que nadie pegue."],t.s)
A.jC=s(["A LA LONA! El codo de {0} entra de arriba abajo. {1} se levanta en el ocho.","A LA LONA! Espinilla de {0} en el cuello. {1} mira a su esquina y se pone de pie."],t.s)
A.e2=s(["\xa1KO! Calla la m\xfasica. {0} no llega a los diez.","\xa1KO! {0} lo deja en la lona y el \xe1rbitro pide la camilla antes de acabar la cuenta."],t.s)
A.lI=s(["\xa1TKO! Tercera cuenta para {0}. El \xe1rbitro le quita el bucal con cuidado."],t.s)
A.dy=s(["{0} entra con las manos y se clava la rodilla de {1}.","{0} patea, {1} la para y devuelve la suya antes de que baje."],t.s)
A.ia=s(["\xa1KO! {0} avanza y el codo de {1} le espera arriba. Cae de rodillas y luego del todo."],t.s)
A.l_=s(["\xa1KO! Derecha de {0} cuando {1} levantaba la pierna. Le pilla a la pata coja."],t.s)
A.j5=s(["\xa1KO! Gancho de {0} al romper el agarre. {1} se va contra las cuerdas y no vuelve."],t.s)
A.fJ=s(["\xa1KO! {0} cambia la rodilla por el uppercut. {1} ten\xeda los brazos abajo."],t.s)
A.dc=s(["\xa1KO! La espinilla de {0} da la vuelta al cuello de {1}. No hace falta contar.","\xa1KO! Patada alta de {0} con la izquierda. {1} cae como si le quitaran el suelo."],t.s)
A.is=s(["\xa1KO! {0} baja la cabeza de {1} y sube la rodilla. Se encuentran a mitad de camino."],t.s)
A.e4=s(["\xa1KO! Codo de {0} en el agarre, sin sitio casi. {1} se escurre por su cuerpo.","\xa1KO! {0} gira y el codo llega por detr\xe1s. {1} no sabe con qu\xe9 le han dado."],t.s)
A.hL=s(["\xa1KO! Gancho de {0} al h\xedgado. {1} se queda en cuclillas, con la mano en el costado."],t.s)
A.hB=s(["\xa1TKO! {0} vuelve al mismo muslo y {1} se cae solo al apoyar."],t.s)
A.h5=s(["Aceite en las piernas. Respira. Camina, teep y camina.","Hielo en la espalda. Este asalto que venga \xe9l al agarre."],t.s)
A.kG=s(["\xa1No le dejes patear! \xa1Al agarre y arriba!","\xa1Ahora es cuando cuenta! \xa1Rodillas, rodillas!","\xa1Vas por detr\xe1s! \xa1M\xe9tele el codo, \xe1brelo!"],t.s)
A.l9=s(["Para, devuelve y sal. Sin lucirte.","Ya est\xe1 ganada. Teep y a bailar.","Vas por delante. Devuelve cada patada y nada m\xe1s."],t.s)
A.bP=s(["Patea siempre con la derecha. P\xe1rala y mete la izquierda.","En el agarre se queda derecho. T\xedrale del cuello hacia abajo."],t.s)
A.ci=s(["Lekkha moun: {0} se palmea el brazo y {1} contesta con otra palmada.","Las manos en gasa, sin guantes. {0} las ense\xf1a abiertas.","{0} baja la frente como un carnero. {1} sabe lo que eso significa.","No hay jueces que convencer. Los dos esperan una buena.","El hne suena agudo y el tambor detr\xe1s. {0} camina en c\xedrculo.","{0} se queda en el centro y le hace gestos a {1} para que venga."],t.s)
A.db=s(["Cabezazo de {0}. Aqu\xed la cabeza es la novena arma. {1} ve borroso.","{0} mete el pu\xf1o envuelto en gasa en el p\xf3mulo de {1}.","Codo de {0} de lado a lado. {1} cierra el ojo.","{0} agarra la nuca y empuja la frente contra la nariz de {1}.","Derecha de {0} a mano casi desnuda. Se oye como una rama.","Patada de {0} al cuello. {1} no se mueve por orgullo."],t.s)
A.ly=s(["Pu\xf1o, codo y cabezazo de {0}, sin separarse.","{0} agarra y pega con lo que tiene m\xe1s cerca. Esta vez, la frente.","{0} mete dos manos y sube la rodilla. La gasa se le empieza a soltar.","Patada baja y derecha de {0}. {1} contesta ri\xe9ndose."],t.s)
A.ke=s(["Rodilla de {0} a las costillas de {1}.","{0} le hunde el pu\xf1o de gasa en el h\xedgado.","Patada media de {0}. {1} se golpea el pecho: otra.","{0} empuja con el pie y {1} se va hasta las cuerdas."],t.s)
A.jp=s(["{0} patea por dentro y a {1} se le va el pie.","{0} cambia de pierna y pega igual de fuerte. {1} deja de sonre\xedr.","Patada de {0} al muslo. Sin espinilleras ni nada.","{0} le pega en la rodilla por fuera. {1} se la sacude.","Otra patada de {0} al mismo sitio."],t.s)
A.lA=s(["{0} tira la frente y {1} aparta la cara. Chocan los hombros.","{0} da en el codo de {1} con la mano de gasa. Le duele a {2}.","{0} frena la patada con la espinilla y se palmea el brazo.","{0} salta con la rodilla y {1} se quita de en medio.","{0} busca agarrar para dar con la cabeza. {1} no le deja cerrar las manos."],t.s)
A.cP=s(["Se dan los dos con la frente. Suena una sola vez.","Pu\xf1o de {0}, pu\xf1o de {1}. Ninguno se cubre.","{0} y {1} se pegan parados en el centro. El tambor los sigue como puede."],t.s)
A.fM=s(["Agarre largo y dos cabezas buscando sitio. {0} encuentra la nariz.","{0} cuelga el peso del cuello de {1} y mete la rodilla."],t.s)
A.en=s(["{0} no se separa: frente, codo, rodilla. {1} aguanta por no caer.","{0} ya no palmea nada. {1} pega con las dos manos.","El tambor va m\xe1s r\xe1pido que {0}. {1} va con el tambor.","{0} pega con todo lo que permite Birmania. {1} sigue de pie, que es lo \xfanico que hace falta.","A {0} le tiemblan las piernas. Su esquina ya tiene la toalla mojada para el tiempo."],t.s)
A.kt=s(["La gasa de {0} ya no es blanca.","{0} tiene un corte en la frente, donde m\xe1s pega."],t.s)
A.lN=s(["Quedan segundos. {0} quiere tumbarlo ya: aqu\xed no se gana de otra forma.","{0} acaba el asalto palme\xe1ndose el brazo delante de {1}."],t.s)
A.ea=s(["Los viejos de la primera fila se r\xeden cada vez que chocan las cabezas.","La gente se levanta para ver si {0} sigue en pie.","La gente tira billetes doblados al ring.","Todo el recinto contesta a la palmada de {0}."],t.s)
A.kP=s(["El \xe1rbitro los separa y mira la gasa de {0}: que se la aprieten.","Se caen los dos agarrados. El \xe1rbitro los levanta por el brazo."],t.s)
A.dB=s(["A LA LONA! La frente de {0} encuentra la barbilla. {1} se levanta a la cuenta.","A LA LONA! Codo de {0}. {1} se pone de pie apret\xe1ndose la gasa."],t.s)
A.f8=s(["A LA LONA! {0} no llega a la cuenta y su esquina pide los dos minutos. Agua por la cabeza, masaje, y vuelve. Ya no hay otro."],t.s)
A.kM=s(["\xa1KO! {0} ya hab\xeda gastado su tiempo. Cuenta completa: gana {1}.","\xa1KO! {0} lo tumba y el tambor se para. {1} no se levanta."],t.s)
A.i2=s(["\xa1TKO! Demasiadas cuentas para {0} en un asalto. Se acab\xf3."],t.s)
A.jf=s(["{0} entra con la cabeza y {1} sube la rodilla.","{0} se conf\xeda. La gasa de {1} le llega a la boca."],t.s)
A.jb=s(["\xa1KO! {0} se lanza con la frente y se encuentra el codo de {1}. Al suelo."],t.s)
A.eO=s(["\xa1KO! Pu\xf1o de gasa de {0} en la mand\xedbula. {1} cae de espaldas."],t.s)
A.ik=s(["\xa1KO! Gancho de {0} en la corta. A {1} le ceden las dos piernas a la vez."],t.s)
A.cm=s(["\xa1KO! {0} levanta el pu\xf1o entre los brazos de {1}. Se acaba la m\xfasica."],t.s)
A.iN=s(["\xa1KO! Patada de {0} detr\xe1s de la oreja. {1} da media vuelta antes de caer."],t.s)
A.dq=s(["\xa1KO! {0} tira del cuello y la rodilla hace el resto. {1} no se levanta."],t.s)
A.i8=s(["\xa1KO! Codo giratorio de {0}. {1} cae con los ojos abiertos."],t.s)
A.kd=s(["\xa1KO! {0} le hunde la gasa en el h\xedgado. {1} se queda hecho un cuatro en la lona."],t.s)
A.iO=s(["\xa1TKO! La pierna de {0} no aguanta otra patada de {1}. Se sienta y dice que no."],t.s)
A.k6=s(["Agua por la cabeza. Respira. Aguantar de pie ya es no perder.","Te vuelvo a apretar la gasa. Este asalto, camina."],t.s)
A.hp=s(["\xa1No hay jueces! \xa1O cae o es empate!","\xa1Ag\xe1rralo y dale con la frente!"],t.s)
A.hI=s(["Frente alta y manos juntas. Que no te abra.","Nos queda el tiempo de esquina. No lo gastes por una tonter\xeda.","Est\xe1 peor que t\xfa. Que venga \xe9l."],t.s)
A.ev=s(["Baja la cabeza antes de entrar. Sube la rodilla ah\xed.","Le duele la mano: tira solo con la izquierda."],t.s)
A.av=new B.t(A.m7,[A.W,A.ki,A.kH,A.kI,A.ed,A.eB,A.eu,A.h6,A.hP,A.dY,A.iz,A.jh,A.h3,A.dI,A.hb,A.f7,A.kl,A.hy,A.jJ,A.ex,A.i0,A.dO,A.hM,A.iP,A.jm,A.ls,A.jZ,A.l5,A.kw,A.dd,A.p,A.hT,A.F,A.G,A.es,A.d5,A.lc,A.eK,A.dL,A.jd,A.iA,A.iK,A.iJ,A.hj,A.ff,A.jq,A.dW,A.df,A.jn,A.eW,A.fZ,A.cG,A.eU,A.cf,A.jI,A.ln,A.p,A.kX,A.F,A.G,A.cl,A.d6,A.fv,A.cw,A.ja,A.k5,A.eo,A.fy,A.bX,A.iE,A.hv,A.hW,A.jk,A.kR,A.bU,A.hK,A.lD,A.jl,A.eX,A.dK,A.cS,A.f6,A.dm,A.c9,A.W,A.iD,A.j1,A.j2,A.c4,A.jT,A.ic,A.fm,A.kr,A.di,A.dV,A.jO,A.ih,A.lr,A.ht,A.jw,A.eq,A.eJ,A.i6,A.eL,A.eC,A.eH,A.i_,A.k9,A.f3,A.fN,A.d8,A.p,A.i3,A.c0,A.l0,A.lv,A.kD,A.hH,A.f9,A.c8,A.j0,A.ec,A.cn,A.dn,A.kg,A.fi,A.jN,A.cX,A.eg,A.ft,A.iy,A.iX,A.eY,A.et,A.jX,A.dU,A.kb,A.iL,A.dv,A.ee,A.iW,A.p,A.ha,A.da,A.bW,A.fq,A.ju,A.eG,A.iw,A.km,A.dP,A.fX,A.co,A.kh,A.hU,A.hA,A.i9,A.kU,A.cB,A.fE,A.cC,A.ib,A.jx,A.p,A.kC,A.jK,A.c2,A.hD,A.dS,A.id,A.k7,A.f2,A.d3,A.cx,A.fx,A.d2,A.kj,A.eP,A.fR,A.hO,A.d1,A.hl,A.ch,A.jM,A.p,A.kF,A.F,A.G,A.j_,A.hY,A.cR,A.ca,A.iB,A.i1,A.lw,A.eb,A.cb,A.hN,A.ie,A.lb,A.h2,A.jE,A.kZ,A.ij,A.h1,A.eM,A.jR,A.hu,A.cL,A.kk,A.p,A.jQ,A.cu,A.fb,A.ku,A.cN,A.dh,A.bJ,A.fP,A.kc,A.ey,A.cp,A.de,A.lp,A.bM,A.h_,A.lF,A.kL,A.hg,A.e_,A.cY,A.kx,A.lz,A.p,A.bR,A.F,A.G,A.jH,A.kS,A.fH,A.lL,A.ce,A.cQ,A.i4,A.io,A.h4,A.fk,A.ck,A.hX,A.dQ,A.iY,A.cK,A.e9,A.cq,A.cZ,A.la,A.kV,A.f0,A.cr,A.ll,A.W,A.kO,A.F,A.G,A.lq,A.cE,A.cO,A.ld,A.dZ,A.e6,A.fl,A.cj,A.cA,A.fr,A.lH,A.eI,A.c3,A.e1,A.fC,A.kA,A.du,A.dw,A.eQ,A.eh,A.at,A.at,A.dX,A.ek,A.bF,A.jj,A.cv,A.dp,A.j9,A.ew,A.l4,A.hi,A.im,A.h0,A.kJ,A.cJ,A.fV,A.hJ,A.dF,A.d4,A.fL,A.hG,A.iU,A.K,A.L,A.dH,A.dx,A.js,A.lO,A.d0,A.j7,A.bH,A.fB,A.cW,A.fw,A.eR,A.cg,A.jS,A.jt,A.k1,A.cz,A.fs,A.fG,A.iH,A.c6,A.dG,A.V,A.jU,A.K,A.L,A.ks,A.kK,A.dE,A.hE,A.kY,A.jL,A.jg,A.iq,A.kv,A.ez,A.lu,A.fh,A.jG,A.jA,A.kW,A.eT,A.eN,A.ds,A.i5,A.V,A.kB,A.K,A.L,A.dt,A.er,A.iG,A.iC,A.jF,A.ir,A.lx,A.l1,A.d_,A.kn,A.hk,A.lg,A.bZ,A.fe,A.dA,A.cM,A.iM,A.cT,A.ep,A.eV,A.V,A.l2,A.K,A.L,A.fn,A.e3,A.lj,A.iF,A.fS,A.bT,A.kQ,A.k3,A.hz,A.lJ,A.dl,A.cs,A.h9,A.k4,A.fF,A.el,A.dR,A.bB,A.fW,A.bA,A.lC,A.fQ,A.lo,A.jz,A.cy,A.fd,A.e0,A.fc,A.hZ,A.kp,A.dC,A.hn,A.ip,A.he,A.hC,A.cU,A.j8,A.dj,A.hr,A.bQ,A.fg,A.eD,A.fz,A.lk,A.i7,A.eE,A.iV,A.jW,A.jy,A.em,A.fI,A.jv,A.h8,A.kq,A.c1,A.ii,A.hV,A.fu,A.jY,A.hF,A.f5,A.ef,A.k0,A.ei,A.cH,A.fj,A.lB,A.hw,A.cV,A.lK,A.fT,A.e7,A.bS,A.l8,A.hQ,A.fA,A.bV,A.il,A.lt,A.lm,A.dT,A.hs,A.bL,A.jc,A.dD,A.cD,A.dN,A.e5,A.k8,A.dM,A.eZ,A.lP,A.f4,A.l6,A.ig,A.eS,A.le,A.e8,A.cd,A.fU,A.lQ,A.ix,A.k2,A.hm,A.kE,A.ji,A.jC,A.e2,A.lI,A.dy,A.ia,A.l_,A.j5,A.fJ,A.dc,A.is,A.e4,A.hL,A.hB,A.h5,A.kG,A.l9,A.bP,A.ci,A.db,A.ly,A.ke,A.jp,A.lA,A.cP,A.fM,A.en,A.kt,A.lN,A.ea,A.kP,A.dB,A.f8,A.kM,A.i2,A.jf,A.jb,A.eO,A.ik,A.cm,A.iN,A.dq,A.i8,A.kd,A.iO,A.k6,A.hp,A.hI,A.ev],t.M)
A.m9={"judo|tanteo#4":0,"judo|suelo#0":1,"judo|suelo#3":2,"sambo|tanteo#6":3,"sambo|suelo#1":4,"sambo|una proyecci\xf3n sobre la espalda#1":5,"sambo|una inmovilizaci\xf3n de veinte segundos#1":6,"sambo|una inmovilizaci\xf3n corta#1":7,"sambo|una proyecci\xf3n perfecta, sin caer con \xe9l#1":8,"combatSambo|tanteo#5":9,"combatSambo|suelo#1":10,"combatSambo|suelo#3":11,"combatSambo|una proyecci\xf3n sobre la espalda#1":12,"combatSambo|una inmovilizaci\xf3n#1":13,"combatSambo|una llave de pierna#1":14,"jiujitsu|tanteo#3":15,"jiujitsu|suelo#0":16,"jiujitsu|suelo#2":17,"jiujitsu|suelo#5":18,"jiujitsu|la montada#1":19,"jiujitsu|la espalda con los ganchos#1":20,"jiujitsu|la rodilla en el vientre#0":21,"jiujitsu|una estrangulaci\xf3n con la solapa#2":22,"sinGi|tanteo#3":23,"sinGi|suelo#2":24,"sinGi|suelo#4":25,"sinGi|enpie#0":26,"sinGi|un derribo pasando la guardia#1":27,"sinGi|la espalda con los ganchos#1":28,"sinGi|una guillotina#0":29,"sinGi|ver.la espalda con los ganchos#1":30,"soloSumision|tanteo#4":31,"soloSumision|suelo#0":32,"soloSumision|suelo#3":33,"soloSumision|enpie#0":34,"soloSumision|la espalda con los ganchos#1":35,"soloSumision|una llave de tal\xf3n#1":36,"soloSumision|una guillotina#1":37,"combateDeSuelo|tanteo#3":38,"combateDeSuelo|suelo#0":39,"combateDeSuelo|suelo#2":40,"combateDeSuelo|suelo#4":41,"combateDeSuelo|enpie#0":42,"combateDeSuelo|un pase de guardia#0":43,"combateDeSuelo|la espalda con los ganchos#0":44,"combateDeSuelo|palmas que obligan a parar#1":45,"combateDeSuelo|una llave de tal\xf3n#1":46,"combateDeSuelo|una estrangulaci\xf3n#0":47,"libre|suelo#0":48,"libre|suelo#3":49,"libre|un derribo a dos piernas#1":50,"libre|la espalda pegada al tapiz#0":51,"libre|la espalda pegada al tapiz#1":52,"greco|tanteo#4":53,"greco|suelo#0":54,"greco|suelo#3":55,"greco|enpie#0":56,"greco|un empuj\xf3n que lo saca del c\xedrculo#1":57,"greco|un punto por pasividad del otro#0":58,"greco|un punto por pasividad del otro#1":59,"greco|un suplex de los de cinco#1":60,"universitaria|tanteo#2":61,"universitaria|tanteo#5":62,"universitaria|tanteo#6":63,"universitaria|suelo#1":64,"universitaria|suelo#3":65,"universitaria|un minuto de m\xe1s encima#1":66,"universitaria|la espalda pegada al tapiz#1":67,"karate|tanteo#6":68,"karate|un pu\xf1o a la contra#0":69,"taekwondo|tanteo#6":70,"taekwondo|una patada a la cabeza#2":71,"sanda|tanteo#6":72,"sanda|una proyecci\xf3n agarrando la pierna#1":73,"sanda|una patada lateral que lo tumba#1":74,"boxeoAmateur|tanteo#1":75,"boxeoAmateur|tanteo#6":76,"boxeoAmateur|un golpe que obliga a contar#1":77,"boxeoAmateur|un golpe del que no se levanta#0":78,"muayAmateur|tanteo#2":79,"muayAmateur|tanteo#7":80,"muayAmateur|un barrido que lo tumba#1":81,"fullContact|tanteo#4":82,"fullContact|un golpe que obliga a contar#0":83,"fullContact|un golpe del que no se levanta#1":84,"boxeo|estudio#3":85,"boxeo|estudio#7":86,"boxeo|falla#2":87,"boxeo|falla#3":88,"boxeo|falla#5":89,"boxeo|falla#7":90,"boxeo|paliza#1":91,"boxeo|paliza#3":92,"boxeo|paliza#5":93,"boxeo|arbitro#3":94,"boxeo|cae#1":95,"boxeo|nollega#0":96,"boxeo|tercera#0":97,"boxeo|ko.uppercut#1":98,"sinGuantes|estudio#2":99,"sinGuantes|falla#1":100,"sinGuantes|falla#2":101,"sinGuantes|falla#4":102,"sinGuantes|paliza#1":103,"sinGuantes|paliza#4":104,"sinGuantes|grada#0":105,"sinGuantes|cae#1":106,"sinGuantes|nollega#1":107,"sinGuantes|tercera#0":108,"kickboxing|estudio#4":109,"kickboxing|piernas#4":110,"kickboxing|falla#0":111,"kickboxing|falla#3":112,"kickboxing|cruce#2":113,"kickboxing|paliza#1":114,"kickboxing|paliza#5":115,"kickboxing|nollega#1":116,"kickboxing|tercera#0":117,"kickboxing|ko.uppercut#0":118,"muayThai|estudio#3":119,"muayThai|combo#4":120,"muayThai|falla#0":121,"muayThai|falla#1":122,"muayThai|falla#3":123,"muayThai|falla#4":124,"muayThai|paliza#1":125,"muayThai|paliza#2":126,"muayThai|paliza#5":127,"muayThai|arbitro#1":128,"muayThai|nollega#0":129,"muayThai|tercera#0":130,"lethwei|estudio#5":131,"lethwei|falla#1":132,"lethwei|falla#2":133,"lethwei|paliza#1":134,"lethwei|paliza#2":135,"lethwei|paliza#4":136,"lethwei|grada#1":137,"lethwei|tiempo#0":138,"lethwei|nollega#0":139,"lethwei|tercera#0":140,"lethwei|ko.patadaBaja#0":141}
A.a=s([1,0],t.t)
A.bO=s([1,1,0],t.t)
A.e=s([1],t.t)
A.bD=s([0,1,1],t.t)
A.bN=s([1,1],t.t)
A.ar=s([1,0,0],t.t)
A.bE=s([0,1,1,0],t.t)
A.bC=s([0,1,0],t.t)
A.m5=new B.t(A.m9,[A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.bO,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.e,A.a,A.e,A.e,A.e,A.a,A.e,A.a,A.a,A.e,A.e,A.e,A.e,A.a,A.a,A.a,A.a,A.a,A.e,A.a,A.e,A.a,A.a,A.a,A.e,A.e,A.a,A.a,A.a,A.a,A.e,A.e,A.bD,A.a,A.a,A.a,A.e,A.a,A.a,A.a,A.e,A.e,A.a,A.a,A.a,A.a,A.a,A.a,A.e,A.e,A.a,A.a,A.a,A.a,A.a,A.e,A.a,A.e,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.bN,A.a,A.e,A.ar,A.a,A.a,A.a,A.a,A.e,A.a,A.a,A.e,A.a,A.e,A.ar,A.a,A.a,A.e,A.a,A.a,A.e,A.a,A.e,A.bE,A.a,A.e,A.a,A.a,A.a,A.a,A.a,A.e,A.e,A.e,A.a,A.bC,A.e,A.a,A.a,A.e,A.e,A.e,A.a,A.e,A.a],B.aa("t<d,j<b>>"))
A.b9=new B.Y(0,"boxeo")
A.ba=new B.Y(1,"sinGuantes")
A.bb=new B.Y(2,"kickboxing")
A.aI=new B.G("agarrar sin pegar",!1,!1,7,"agarrar")
A.v=new B.G("golpe bajo",!0,!0,1,"golpeBajo")
A.Z=new B.G("cabezazo",!0,!0,6,"cabezazo")
A.z=new B.G("golpe a la nuca",!1,!1,3,"nuca")
A.j3=s([A.aI,A.v,A.Z,A.z],t.q)
A.X=new B.G("dedo en el ojo",!0,!0,0,"dedoEnOjo")
A.k_=s([A.v,A.Z,A.X,A.z],t.q)
A.ms=new B.G("codazo ilegal",!1,!1,9,"codoIlegal")
A.jr=s([A.aI,A.v,A.ms,A.z],t.q)
A.aG=new B.G("agarrarse a las cuerdas",!1,!1,8,"agarrarCuerdas")
A.hh=s([A.v,A.aG,A.Z],t.q)
A.eF=s([A.v,A.aG,A.z],t.q)
A.m6=new B.aV([A.b9,A.j3,A.ba,A.k_,A.bb,A.jr,A.U,A.hh,A.T,A.eF],B.aa("aV<Y,j<G>>"))
A.ma=new B.a0(0,"codoDeCero")
A.ax=new B.a0(1,"corazonDeGuerrero")
A.ay=new B.a0(2,"cintaNegraEnBjj")
A.mb=new B.a0(3,"manosDePiedra")
A.az=new B.a0(4,"motorDiesel")
A.mc=new B.a0(5,"reflexosDeVibora")
A.md=new B.i(10,10)
A.Y=new B.G("rodillazo a un rival en el suelo",!0,!1,2,"rodillazoIlegal")
A.mt=new B.G("agarrar el guante",!1,!1,5,"agarrarGuante")
A.aH=new B.G("agarrarse a la jaula",!1,!1,4,"agarrarJaula")
A.mu=B.f_("fr")
A.mv=B.f_("m")
A.aJ=new B.ah(0,"mano")
A.mw=new B.ah(1,"pie")
A.N=new B.ah(2,"rodilla")
A.a0=new B.ah(3,"costillas")
A.mx=new B.ah(4,"hombro")})();(function staticFields(){$.d_=null
$.P=B.c([],t.f)
$.ed=null
$.e1=null
$.e0=null
$.eT=null
$.eJ=null
$.eW=null
$.di=null
$.dp=null
$.dT=null
$.d3=B.c([],B.aa("f<j<m>?>"))})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"is","f3",()=>B.dj("_$dart_dartClosure"))
s($,"ir","dZ",()=>B.dj("_$dart_dartClosure_dartJSInterop"))
s($,"iG","fe",()=>B.c([new J.bI()],B.aa("f<bb>")))
s($,"iv","f4",()=>B.a9(B.cT({
toString:function(){return"$receiver$"}})))
s($,"iw","f5",()=>B.a9(B.cT({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"ix","f6",()=>B.a9(B.cT(null)))
s($,"iy","f7",()=>B.a9(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"iB","fa",()=>B.a9(B.cT(void 0)))
s($,"iC","fb",()=>B.a9(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"iA","f9",()=>B.a9(B.ei(null)))
s($,"iz","f8",()=>B.a9(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"iE","fd",()=>B.a9(B.ei(void 0)))
s($,"iD","fc",()=>B.a9(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"iF","cf",()=>B.dW(A.mv))})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBufferView:B.b7,Int32Array:B.bP})
hunkHelpers.setOrUpdateLeafTags({ArrayBufferView:false,Int32Array:true})
B.aI.$nativeSuperclassTag="ArrayBufferView"
B.bk.$nativeSuperclassTag="ArrayBufferView"
B.bl.$nativeSuperclassTag="ArrayBufferView"
B.b6.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=B.ib
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()