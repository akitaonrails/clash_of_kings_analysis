bit64 = bit64 or {}
bit64.data64 = {}
local bitLen = 64

for i=1,bitLen do
    bit64.data64[i]=2^(bitLen-i)
end

function bit64._b2d(arg)
    local nr=0
    for i=1,bitLen do
        if arg[i] ==1 then
            nr=nr+bit64.data64[i]
        end
    end
    return  nr
end

function bit64._d2b(arg)
    arg = arg >= 0 and arg or (0xFFFFFFFF + arg + 1)
    local tr={}
    for i=1,bitLen do
        if arg >= bit64.data64[i] then
            tr[i]=1
            arg=arg-bit64.data64[i]
        else
            tr[i]=0
        end
    end
    return   tr
end

function  bit64._and(a,b)
    local op1=bit64._d2b(a)
    local op2=bit64._d2b(b)
    local r={}

    for i=1,bitLen do
        if op1[i]==1 and op2[i]==1  then
            r[i]=1
        else
            r[i]=0
        end
    end
    return  bit64._b2d(r)

end

function bit64._rshift(a,n)
    local op1=bit64._d2b(a)
    n = n <= bitLen and n or bitLen
    n = n >= 0 and n or 0

    for i=bitLen, n+1, -1 do
        op1[i] = op1[i-n]
    end
    for i=1, n do
        op1[i] = 0
    end

    return bit64._b2d(op1)
end

function bit64._not(a)
    local op1=bit64._d2b(a)
    local r={}

    for i=1,bitLen do
        if  op1[i]==1   then
            r[i]=0
        else
            r[i]=1
        end
    end
    return bit64._b2d(r)
end

function bit64._or(a,b)
    local op1=bit64._d2b(a)
    local op2=bit64._d2b(b)
    local r={}

    for i=1,bitLen do
        if op1[i]==1 or op2[i]==1  then
            r[i]=1
        else
            r[i]=0
        end
    end
    return bit64._b2d(r)
end

bit64.band   = bit64.band or bit64._and
bit64.rshift = bit64.rshift or bit64._rshift
bit64.bnot   = bit64.bnot or bit64._not