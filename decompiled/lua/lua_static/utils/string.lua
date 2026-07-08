-- @Author: tangwen
-- @Date:   2019-05-24 15:31:34
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-20 11:38:59

function string.format_custom(format, ...)
    local args = {...}
    local match_no = 1
    for pos, _ in string.gmatch(format, "()%%.-(%a)") do
        if type(args[match_no]) == 'boolean' then
            args[match_no] = tostring(args[match_no])
        elseif type(args[match_no]) == 'nil' then
            args[match_no] = 'nil'
        elseif type(args[match_no]) == 'userdata' then
            args[match_no] = 'userdata'
        elseif type(args[match_no]) == 'table' then
            args[match_no] = 'table'
        elseif type(args[match_no]) == 'function' then
            -- dump(args[match_no],'table')
            args[match_no] = 'function'
        end
        match_no = match_no + 1
    end

    return string.format(format,unpack(args))
end


function string.isNilOrEmpty( str )
    return (not str) or str == ''
end

--trimCh should be a char
function string.lstrip( str,trimCh )
    trimCh = trimCh or ' '
    if string.len(trimCh) > 1 then
        return str
    end

    local start
    for i=1,string.len(str) do
        if string.byte(str,i) == string.byte(trimCh,1) then
            start = i
        else
            break
        end
    end

    return start and string.sub(str,start+1) or str
end

function string.charAt( str,idx )
    assert(str)
    assert(idx)

    local len = string.len(str)
    assert(idx>=1 and idx <= len)
    return string.char(string.byte(str,idx))
end

function string.headCharToUp( str )
    assert(not string.isNilOrEmpty(str))
    local len = string.len(str)
    if len == 1 then
        return string.upper(str)
    else
        return string.upper(string.charAt(str,1)) .. string.sub(str,2)
    end
end

--[[
    按多个分隔符 分隔字符串为多维数组
    x;y|z;w  按|; 分隔成{{x,y},{z,w}} 
]]
function string.splitNSep( str,splitSep )
    assert(str)
    assert(splitSep)

    if string.isNilOrEmpty( str ) then
        return {}
    end

    local sepLen = string.len(splitSep)
    if sepLen == 1 then
        return string.split(str,splitSep)
    end

    local res = {}
    local function split_sub( str1,r,lvl,tk,tr )
        local t_desc = string.split(str1,string.charAt(splitSep,lvl))
        if lvl == sepLen then
            tr[tk] = t_desc
        else
            for k,v in ipairs(t_desc) do
                r[k] = r[k] or {}
                split_sub(v,r[k],lvl+1,k,r)
            end
        end
    end

    split_sub(str,res,1)
    return res
end

function string.readbleStr( str,specArr,defaultArr )
    if specArr and not table.isNilOrEmpty(specArr) and not table.isNilOrEmpty(defaultArr) then
        local i = table.findVar(specArr,str)
        if i then
            return defaultArr[i]
        end
    end
    return str
end

-- 取数字的pointNum位小数点，若为整数，则不保留小数点
function string.pointNf(num, pointNum)
    if num == math.floor(num) then
        return tostring(num)
    else
        local showrate = string.format('%.'..pointNum..'f', tostring(num))
        return showrate
    end
end

function string.findNumWithPattern( str,pattern )
    local m = string.match(str,pattern)
    return m and string.sub(m,string.find(m,"%d+"))
end

function string.join( splitchar, ... )
    return table.concat({...},splitchar or '')
end
