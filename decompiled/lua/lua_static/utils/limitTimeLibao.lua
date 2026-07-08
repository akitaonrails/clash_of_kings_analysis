-- @Author: tangwen
-- @Desc:   持续时间存在本地的限时礼包
-- @Note:   None

local limitTimeLibao = class("limitTimeLibao")
utils.limitTimeLibao = limitTimeLibao
local SaveKeyPrefix = "ltlb_"
local ALlKeySaved = "all_ltlb"

-- 静态方法 获取所有已经存过的限时礼包id
function limitTimeLibao.getAllSavedId(  )
    local all_saved_ltLibao = limitTimeLibao.s_all_saved_ltLibao
    if not all_saved_ltLibao then
        local res_str = utils.accessLocal( ALlKeySaved, nil, '' )
        all_saved_ltLibao = string.isNilOrEmpty( res_str ) and {} or string.split( res_str, ',' )
        limitTimeLibao.s_all_saved_ltLibao = all_saved_ltLibao
    end
    return all_saved_ltLibao
end

function limitTimeLibao.dumpAllSavedLibao(  )
    local r = limitTimeLibao.getAllSavedId()
    local r2 = {}
    for _,v in ipairs(r) do
        local tk = SaveKeyPrefix .. v
        table.insert(r2,{ v,utils.accessLocal( tk, nil, 'nil' ) })
    end

    utils.dump( r2, "dumpAllSavedLibao,,," )
end

function limitTimeLibao.cleanAllSavedLibao(  )
    local r = limitTimeLibao.getAllSavedId()
    for _,v in ipairs(r) do
        local tk = SaveKeyPrefix .. v
        utils.accessLocal( tk, '' )
    end
    utils.accessLocal( ALlKeySaved, '' )
    limitTimeLibao.s_all_saved_ltLibao = nil
end

function limitTimeLibao:ctor( libaoId, ignoreUpdate )
    local libaoData = nil
    if type(libaoId) == "string" then
        local list = LiBaoController.getInstance():getGoldExchangeList()
        libaoData = list[libaoId]
    elseif type(libaoId) == "table" then
        libaoData = libaoId
    end

    if not libaoData then
        return
    end

    self.m_libaoData = libaoData

    if not ignoreUpdate then
        self:updateEndTimeStamp()
    end
end

function limitTimeLibao:getLibaoId(  )
    return self.m_libaoData and self.m_libaoData.id
end

function limitTimeLibao:getLibaoSaveKey(  )
    local id = self:getLibaoId()
    if not id then
        return
    end

    return SaveKeyPrefix .. id
end

function limitTimeLibao:getLastSavedTime(  )
    local key = self:getLibaoSaveKey()
    if not key then
        return -1
    end

    local tv = utils.accessLocal( key, nil, '0' )
    return tonumber(tv) or 0
end

function limitTimeLibao:setEndTimeStamp( et )
    local last_st = self:getLastSavedTime()
    if last_st == -1 then
        return
    end

    if tonumber(et) > last_st then
        limitTimeLibao.s_all_saved_ltLibao = nil
        
        local key = self:getLibaoSaveKey()
        utils.accessLocal( key, tostring(et) )

        local all_saved = utils.accessLocal( ALlKeySaved, nil, '' )
        local all_arr = string.isNilOrEmpty( all_saved ) and {} or string.split( all_saved, ',' )

        table.insertUnique( all_arr, self:getLibaoId() )
        local res_str = table.concat(all_arr,',')
        utils.accessLocal( ALlKeySaved, res_str )
    end
end

function limitTimeLibao:updateEndTimeStamp(  )
    local libaoData = self.m_libaoData

    if self:isTimeValid() then
        -- 上一个时间还有效,不更新时间cuo
    elseif not string.isNilOrEmpty( libaoData.para12 ) and tonumber(libaoData.para12) then
        self:setEndTimeStamp( tostring( tonumber( libaoData.para12) + utils.timeNow(  ) ))
    end
end

function limitTimeLibao:isTimeValid(  )
    local last_st = self:getLastSavedTime()
    if last_st == -1 then
        return false
    end

    return utils.timeNow(  ) < last_st
end

function limitTimeLibao:isValid(  )
    local last_st = self:getLastSavedTime()
    if last_st == -1 then
        return false
    end

    local libaoIns = LiBaoController.getInstance()
    local itemData = libaoIns:getGoldExchangeItemById(self:getLibaoId())
    if itemData then
        local mgrIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
        local cur,max = mgrIns:getLiBaoBuyTimes(itemData),libaoIns:getLiBaoMaxCount(itemData)

        if max > 0 and cur >= max then
            return false
        end

        return utils.timeNow(  ) < last_st
    end

    return false
end

function limitTimeLibao:setInValid(  )
    local last_st = self:getLastSavedTime()
    if last_st == -1 or last_st == 0 then
        return
    end

    local key = self:getLibaoSaveKey()
    utils.accessLocal( key, '0' )
end

return limitTimeLibao