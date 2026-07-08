-- @Author: tangwen
-- @Date:   2019-05-24 15:28:02
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-31 19:27:50

function table.isNilOrEmpty( tbl )
    -- if not tbl then
    --     return true
    -- end

    -- if #table.keys(tbl) == 0 then
    --     return #tbl == 0
    -- end

    -- return false

    return not tbl or _G.next( tbl ) == nil
end

function table.find( t,func )
    for key,var in pairs(t) do
        if func(var) then
            return var,key
        end
    end
    return nil
end

function table.findAll( t,func )
    local res = {}
    for key,var in pairs(t) do
        if func(var) then
            table.insert(res,var)
        end
    end
    return res
end

function table.findVar( t,v )
    for key,var in ipairs(t) do
        if var == v then
            return key
        end
    end
    return nil
end

function table.rFindVar( t,v )
    for key,var in ripairs(t) do
        if var == v then
            return key
        end
    end
    return nil
end

function table.contains( t,v )
    for key,var in ipairs(t) do
        if var == v then
            return true
        end
    end
    return false
end

--[[
    批量删除table中指定idx集合
    originTable = {1,200,3,400,5}
    indexTable = {2,4}
    删除后table = {1,3,5}
]]
function table.removeByBat(originTable, indexTable)
    if originTable== nil or indexTable == nil or #originTable==0 or #indexTable == 0 then
        return
    end 
    table.sort(indexTable,function ( first,second )
        return first < second
    end)
    
    for k=1,#indexTable do 
        table.remove(originTable,indexTable[k] + 1 - k)
    end 
end

function table.insertWithSort(t, v, func)

    func = func or function(first, second) return first <= second end

    local idx = table.maxn(t) + 1
    while idx > 1 do
        if func(t[idx - 1], v) then
            break
        else
            idx = idx - 1
        end
    end
    table.insert(t, idx, v)
end

function table.insertUnique( t,v,func )
    if func then
        if not table.find(t,func) then
            table.insert(t,v)
            return true
        end
    else
        if not table.findVar(t,v) then
            table.insert(t,v)
            return true
        end
    end
    return false
end

-- 找出table中的极值
function table.findUltimate( t,func,isMax )
    local r,idx = nil,nil
    local ts = nil
    if isMax then
        for i,var in ipairs(t) do
            ts = func(var)
            if not r or (ts and ts > r ) then
                r = ts
                idx = i
            end
        end
    else
        for i,var in ipairs(t) do
            ts = func(var)
            if not r or (ts and ts < r ) then
                r = ts
                idx = i
            end
        end
    end
    return r,idx
end

--[[
    用来将前端表转为数组格式
]]
function table.map2arr( tMap,comp )
    comp = comp or function ( first,second )
        return tonumber(first.id) < tonumber(second.id)
    end
    assert(not table.isNilOrEmpty(tMap))
    local key_arr = table.keys(tMap)
    local res = {}
    for _,v in ipairs(key_arr) do
        table.insertWithSort(res,tMap[v],comp)
    end
    return res
end

--[[
    map 修改key ,以新 key 索引表
]]
function table.mapChangeKey( tMap,dstKey )
    if not table.isNilOrEmpty( tMap ) then
        local r = {}
        local check_k = false
        for k,v in pairs(tMap) do
            if not check_k then
                check_k = true
                local all_keys = table.keys(v)
                if not table.contains( all_keys, dstKey ) then
                    return tMap
                end
            end

            r[v[dstKey]] = v
        end
        return r
    end

    return tMap
end

--[[
    按num 个一组 划分table
]]
function table.mergeToGroup( t,num )
    assert(not table.isNilOrEmpty(t))
    num = num or 2
    if num == 1 then
        return t
    end

    local res = {}
    local oriLen = #t
    local ct = 0
    local temp = {}
    for i,v in ipairs(t) do
        table.insert(temp,v)

        ct = (ct + 1) % num

        if ct == 0 or i == oriLen then
            table.insert(res,temp)
            temp = {}
        end
    end
    return res
end

function table.mergeByKeys( dst_tbl,src_tbl,merge_keys )
    if table.isNilOrEmpty( dst_tbl ) or table.isNilOrEmpty( src_tbl ) or table.isNilOrEmpty( merge_keys ) then
        return
    end
    
    for _,v in ipairs(merge_keys) do
        if src_tbl[v] then
            dst_tbl[v] = src_tbl[v]
        end
    end
end

--[[
    将一个表中指定的key 对就的值转换为number
]]
function table.valueToNumber( t,key_arr )
    assert(t)
    assert(key_arr)
    for k,v in ipairs(key_arr) do
        t[v] = tonumber(t[v])
    end
end

function table.append( tb1,tb2 )
    if not tb1 or table.isNilOrEmpty(tb2) then
        return
    end

    for _,v in ipairs(tb2) do
        table.insert(tb1,v)
    end
end

function table.sub( tbl,startIdx,endIdx )
    local r = {}
    local r_len = #tbl
    endIdx = (not endIdx or endIdx == -1) and r_len or math.min(endIdx,r_len)
    for i=startIdx,endIdx do
        table.insert(r,tbl[i])
    end
    return r
end

function table.filterKey( tbl,key )
    local r = {}
    for _,v in ipairs(tbl) do
        table.insert(r,v[key])
    end
    return r
end

function table.countKey( tbl,func )
    local all_t = table.findAll( tbl, func )
    return #all_t
end

function table.reverse(tbl)
	local i, j = 1, #tbl

	while i < j do
		tbl[i], tbl[j] = tbl[j], tbl[i]

		i = i + 1
		j = j - 1
	end
end

function table.watch(tbl, get_func, set_func)
    assert(tbl, "tbl is nil")

    local _t = tbl
	tbl = {}
	local mt = {
		__index = function (t,k)
            if get_func then
                get_func(k)
            end
			return _t[k]
		end, 
		__newindex = function (t,k,v)
            if set_func then
                set_func(k,v)
            end
			_t[k] = v
		end
	}
	setmetatable(tbl, mt)
    return tbl
end

function table.equals(tbl1, tbl2)
    if table.isNilOrEmpty(tbl1) then
        return table.isNilOrEmpty(tbl2)
    end

    if table.isNilOrEmpty(tbl2) then
        return false
    end

    if #tbl1 == #tbl2 then
        for i, v in ipairs(tbl1) do
            if v ~= tbl2[i] then
                return false
            end
        end
        return true
    end

    return false
end

-- 非散列table乱序洗牌
function table.shuffle(tbl)
    if not table.isNilOrEmpty(tbl) then
        local maxIndex = #tbl
        while maxIndex > 1 do
            local n = math.random(1, maxIndex - 1)
            if tbl[n] ~= nil then
                tbl[maxIndex], tbl[n] = tbl[n], tbl[maxIndex]
                maxIndex = maxIndex - 1
            end
        end
    end
    return tbl
end