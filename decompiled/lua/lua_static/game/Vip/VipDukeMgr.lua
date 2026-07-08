-- @Author: tangwen
-- @Desc:   vip 扩充 管理类
-- @Note:   None

local VipDukeMgr = class("VipDukeMgr")

local Merge_Keys = {
    "nowLevel",
    "nowExp"
}

local _instance = nil
function VipDukeMgr.getInstance()
    if _instance == nil then
        _instance = VipDukeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function VipDukeMgr:ctor(  )
    self.m_nobilityEvent = utils.getEventClass(  ):create()
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPayment,self)
end

function VipDukeMgr:onPayment(  )
    if self:isDukeSystemOpen() then
        self:tryRequestDukeInfo()
    end
end

function VipDukeMgr:purge(  )
    self.m_dukeFlag = nil
end

function VipDukeMgr:getNobilityEvent(  )
    return self.m_nobilityEvent
end

function VipDukeMgr:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function VipDukeMgr:isDukeSystemOpen(  )
    return self:_isOpen('m_dukeFlag','nobility')
end

function VipDukeMgr:isVipUIChangeForDukeSystem(  )
    return self:isDukeSystemOpen()
end

function VipDukeMgr:getDukeNameByLevel( lvl )
    local lvl2GroupData = self:getLocalData()
    return lvl2GroupData and lvl2GroupData[lvl] and lvl2GroupData[lvl].nobility and getLang(lvl2GroupData[lvl].nobility) or getLang("350459")
end

function VipDukeMgr:getLocalData( lvl )
    local localData = self.m_localData
    if not localData then
        localData = CCCommonUtilsForLua:getGroupByKey("nobility")
        self.m_localData = localData
    end

    local lvl2GroupData = self.m_lvl2GroupData
    if not lvl2GroupData then
        lvl2GroupData = table.mapChangeKey(localData,'level')
        self.m_lvl2GroupData = lvl2GroupData
    end

    -- utils.dump( lvl2GroupData, 'lvl2GroupData here is,,,' )

    return lvl and lvl2GroupData[lvl] or lvl2GroupData
end

function VipDukeMgr:id2icon( id )
    return self.m_id_2_icon and self.m_id_2_icon[id[1]] or "science_mil_a_2"
end

-- 获取作用号加成的全等级数据
function VipDukeMgr:getLocalDataWhole( lvl )
    local lvl2Whole = self.m_lvl2Whole
    if table.isNilOrEmpty(lvl2Whole) then
        lvl2Whole = {}
        local lvl2GroupData = self:getLocalData()
        local lvl_keys = table.keys(lvl2GroupData)
        table.sort(lvl_keys,function(f,s) 
            return tonumber(f) < tonumber(s)
        end)

        local id_2_icon = self.m_id_2_icon
        if not id_2_icon then
            id_2_icon = {}
            self.m_id_2_icon = id_2_icon
        end

        local r = {}
        for i,v in ipairs(lvl_keys) do
            r[i] = {}
            local now_r = r[i]

            local info = clone(lvl2GroupData[v])
            lvl2Whole[v] = info
            now_r.effect = string.splitNSep(info.effect,"|;")
            now_r.icon = string.split(info.icon,"|")
            for i3,v3 in ipairs(now_r.effect) do
                id_2_icon[v3[1]] = now_r.icon[i3]
            end

            info.effect = now_r.effect 
            info.icon = now_r.icon

            info.update_ = {}
            info.new_ = {}

            local prev_i = tonumber(v) - 1
            if prev_i > 0 then
                local prev_r = clone(r[prev_i])
                info.effect = prev_r.effect
                info.icon = prev_r.icon

                local merged = {}
                for i1,v1 in ipairs(prev_r.effect) do
                    local eId,eNum = unpack(v1)
                    for i2,v2 in ipairs(now_r.effect) do
                        local eId2,eNum2 = unpack(v2)
                        if eId == eId2 and eNum2 ~= '0' then
                            v1[2] = tostring(tonumber(eNum) + tonumber(eNum2))
                            table.insert(merged,eId)
                            table.insert(info.update_,eId)
                        end
                    end
                end

                for i2=1,#now_r.effect do
                    local cur = now_r.effect[i2]
                    local eId2,eNum2 = unpack(cur)
                    if not table.contains(merged,eId2) then
                        table.insert(prev_r.effect,cur)
                        table.insert(info.new_,eId2)
                    end
                end

                for i2,v2 in ipairs(r[i].icon) do
                    table.insertUnique(prev_r.icon,v2)
                end
            end
        end

        self.m_lvl2Whole = lvl2Whole
    end
    return lvl and lvl2Whole[lvl] or lvl2Whole
end

function VipDukeMgr:tryRequestDukeInfo(  )
    utils.requestServer( 'nobility.data', nil, nil, function ( tbl )
        -- utils.dump( tbl, 'request nobility.data,,,,' )
        table.sort( tbl.nobilityArray,function ( f,s )
            return tonumber(f.level) < tonumber(s.level)
        end )
        self.m_nobilityData = tbl

        -- self:refreshView(tbl)
        self.m_nobilityEvent:emit(tbl)
    end )
end

function VipDukeMgr:getNobilityData(  )
    return self.m_nobilityData
end

function VipDukeMgr:getShopMgrIns(  )
    local shopMgrIns = self.m_shopMgrIns
    if not shopMgrIns then
        shopMgrIns = require("game.Vip.VipDukeShopMgr").getInstance()
        self.m_shopMgrIns = shopMgrIns
    end
    return shopMgrIns
end

function VipDukeMgr:getCurDukeLevel(  )
    return self.m_nobilityData and self.m_nobilityData.nowLevel or '0'
end

function VipDukeMgr:getLibaoShowType(  )
    return "268"
end

function VipDukeMgr:getDukeDiamonLibao(  )
    local show_type = self:getLibaoShowType()
    local modifyMgrIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
    local libaos = modifyMgrIns:getLibaoByShowType(self:getLibaoShowType())
    return libaos
end

function VipDukeMgr:getDukeDiamonLibaoByLvl( lvl,libaos )
    libaos = libaos or self:getDukeDiamonLibao()
    local findInfo = table.find( libaos, function ( cur )
        return cur.nobilityLevel == lvl
    end )

    return findInfo
end

function VipDukeMgr:onDukePoint( tbl )
    if not table.isNilOrEmpty( self.m_nobilityData ) then
        table.mergeByKeys( self.m_nobilityData, tbl, Merge_Keys )
        self:getDukePointEvent():emit(self.m_nobilityData)
    end
end

function VipDukeMgr:setTodayHadClainm(  )
    if not table.isNilOrEmpty(self.m_nobilityData) then
        self.m_nobilityData.rewardedToday = '1'
    end
end

function VipDukeMgr:getDukePointEvent(  )
    local dukePtEent = self.m_dukePtEent
    if not dukePtEent then
        dukePtEent = utils.getEventClass(  ):create()
        self.m_dukePtEent = dukePtEent
    end
    return dukePtEent
end

return VipDukeMgr