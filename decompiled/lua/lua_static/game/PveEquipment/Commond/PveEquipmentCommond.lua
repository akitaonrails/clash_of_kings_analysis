---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包命令类
---------------------------------------------------------------------------------------------
local PveEquipmentCommond = class("PveEquipmentCommond")

---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:ctor()
    self.pveEquipMgr = PveEquipmentMgr.getInstance()
end
---------------------------------------------------------------------------------------------
--  reqData -- 获取装备数据 
--  协议：pve_equip.pageData                                                                  
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称    | 类型  |  注释 
--       pageNo  | int  |  第几页，数据，默认0。与服务器约定-1时为获取全部数据。                                                   
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称	        | 类型	     | 注释 
--       uuid	        | String	| 装备唯一id 
--       uid	        | String	| 玩家id 
--       on	            | int	    | 是否穿戴 0未穿戴 1穿戴 
--       configId	    | int       | 对应配置id 
--       extraProperty	| String	| 随机属性 6763;1|6764;1 
--       power	        | long	    | 装备战力
---------------------------------------------------------------------------------------------                                                  
function PveEquipmentCommond:reqData()
	local cmd = 'pve_equip.pageData'
	local params = {
		{"pageNo", CCInteger:create(-1)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        self.pveEquipMgr:getEquipModel():setLimitNum(atoi(tbl.limit))
        self.pveEquipMgr:getEquipModel():setLockLimitNum(atoi(tbl.lockLimit))
        self:parseData(tbl.pageData)
        gNotifierCenter:trigger(PveEquipmentEvents.ON_BAG_EQUIPMENT_DATA_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPageData -- 获取已装备数据 -- 协议：pve_equip.wornEquip
---------------------------------------------------------------------------------------------
--  协议返参：
--       名称	        | 类型	     | 注释
--       wornEquipArr   | list	    | 已装备列表
---------------------------------------------------------------------------------------------                                                  
function PveEquipmentCommond:reqWearEquipmentData()
	local cmd = 'pve_equip.wornEquip'
	local params = nil
	utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseWearEquipmentData(tbl.wornEquipArr)
        gNotifierCenter:trigger(PveEquipmentEvents.ON_INEQUIP_DATA_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
--  reqWearPveEquip -- 穿戴pve装备 根据服务器提供协议此时没有穿着的装备
--  协议：pve_equip.putOn                                                                  
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称    | 类型     |  注释 
--       uuid    | String   |  装备uuid                                                   
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称       | 类型      | 注释 
--       equip      | equip     | 装备数据结构，参考 reqData 内
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqWearPveEquip(uuid)
	local cmd = 'pve_equip.putOn'
	local params = {
		{"uuid", CCString:create(uuid)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        self:touchLoaclXmlData({tbl.equip})
        self:addOneWearEquipData(tbl.equip)
        self:updateBagData(tbl.equip)
        LuaController:flyHint("", "", getLang("119030"))
        gNotifierCenter:trigger(PveEquipmentEvents.PUT_ON_EQUIPMENT_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipTakeOff -- 脱下pve装备
--  协议：pve_equip.takeOff
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称    | 类型     |  注释 
--       uuid    | String   |  装备uuid                                                   
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称       | 类型      | 注释 
--       equip      | equip     | 装备数据结构，参考 reqData 内
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipTakeOff(uuid)
	local cmd = 'pve_equip.takeOff'
	local params = {
		{"uuid", CCString:create(uuid)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        self:touchLoaclXmlData({tbl.equip})
        self:updateBagData(tbl.equip)
        self:clearWearEquipDataByType(tbl.equip._xmlData.type)
        gNotifierCenter:trigger(PveEquipmentEvents.TAKE_OFF_EQUIPMENT_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipReplace -- 替换装备
--  协议：pve_equip.replace
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称    | 类型     |  注释 
--       ouuid   | String   |  被替换装备uuid
--       uuid    | String   |  装备uuid     
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称       | 类型      | 注释 
--       oldEquip   | equip     | 被替换装备
--       equip      | equip     | 装备数据结构，参考 reqData 内
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipReplace(ouuid, uuid)
	local cmd = 'pve_equip.replace'
	local params = {
		{"ouuid", CCString:create(ouuid)},
        {"uuid", CCString:create(uuid)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        self:touchLoaclXmlData({tbl.equip})
        self:updateBagData(tbl.equip)
        self:addOneWearEquipData(tbl.equip)
        self:touchLoaclXmlData({tbl.oldEquip})
        self:updateBagData(tbl.oldEquip)
        LuaController:flyHint("", "", getLang("119030"))
        gNotifierCenter:trigger(PveEquipmentEvents.PUT_ON_EQUIPMENT_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipDiscard -- 丢弃装备
--  协议：pve_equip.discard
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称    | 类型     |  注释 
--       uuid    | String   |  装备uuid                                                   
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称       | 类型      | 注释 
--       equip      | equip     | 装备数据结构，参考 reqData 内
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipDiscard(uuid)
	local cmd = 'pve_equip.discard'
	local params = {
		{"uuid", CCString:create(uuid)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        self:clearBagEquipDataByUuid(tbl.equip)
        gNotifierCenter:trigger(PveEquipmentEvents.DISCARD_EQUIPMENT_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipDiscardBatch -- 丢弃装备
--  协议：pve_equip.discardBatch
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称           | 类型     |  注释 
--       equipIdArr     | Array   |  装备uuid列表                                               
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称           | 类型      | 注释 
--       pageData       | list      | 装备列表
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipDiscardBatch(uuidArr)
	local cmd = 'pve_equip.discardBatch'
	local params = {
		{"equipIdArr", uuidArr}
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        --丢弃成功
        --52631180=所选物品已丢弃
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52631180"))
        self:parseData(tbl.equipArr)
        gNotifierCenter:trigger(PveEquipmentEvents.DISCARD_EQUIPMENT_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipLockBatch -- 锁定装备
--  协议：pve_equip.lock
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称           | 类型     |  注释 
--       equipIdArr     | Array   |  装备uuid列表                                               
---------------------------------------------------------------------------------------------
--  协议返参： 
--       名称           | 类型      | 注释 
--       equipIdArr       | list      | 装备uuid列表
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipLockBatch(uuidArr)
	local cmd = 'pve_equip.lock'
	local params = {
		{"equipIdArr", uuidArr}
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        for i,uuid in ipairs(tbl.infoDic.equipIdArr) do
            local allBagEquipData = self.pveEquipMgr:getEquipModel():getBagData()
            local info, idx = table.find(allBagEquipData, function(cur)
                return cur.uuid == uuid
            end)
            if info then
                allBagEquipData[idx].lock = "1"
            end
        end
        gNotifierCenter:trigger(PveEquipmentEvents.ON_BAG_EQUIPMENT_DATA_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  reqPveEquipUnlockBatch -- 解锁装备
--  协议：pve_equip.unlock
---------------------------------------------------------------------------------------------
--  协议入参： 
--       名称           | 类型     |  注释 
--       equipIdArr     | Array   |  装备uuid列表                                               
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqPveEquipUnlockBatch(uuidArr)
	local cmd = 'pve_equip.unLock'
	local params = {
		{"equipIdArr", uuidArr}
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
        for i,uuid in ipairs(tbl.infoDic.equipIdArr) do
            local allBagEquipData = self.pveEquipMgr:getEquipModel():getBagData()
            local info, idx = table.find(allBagEquipData, function(cur)
                return cur.uuid == uuid
            end)
            if info then
                allBagEquipData[idx].lock = "0"
            end
        end
        gNotifierCenter:trigger(PveEquipmentEvents.ON_BAG_EQUIPMENT_DATA_BACK)
	end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 数据转换到Model中            
---------------------------------------------------------------------------------------------                                           
--    入参 -- pageData：服务器返回的装备详细数据
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:parseData(pageData)
    self:touchLoaclXmlData(pageData)
    local model = self.pveEquipMgr:getEquipModel()
    model:setData(pageData)
end
---------------------------------------------------------------------------------------------
--  parseWearEquipmentData -- 穿戴装备数据转换到Model中
---------------------------------------------------------------------------------------------                                           
--    入参 -- wornEquipArr ：已装备列表
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:parseWearEquipmentData(wornEquipArr)
    self:touchLoaclXmlData(wornEquipArr)
    local model = self.pveEquipMgr:getEquipModel()
    model:setWearEquipmentData(wornEquipArr)
end
---------------------------------------------------------------------------------------------
-- updateBagData -- 更新背包中的装备
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:updateBagData(equipData)
    if not equipData then
        return
    end
    local allBagEquipData = self.pveEquipMgr:getEquipModel():getBagData()
    local info, idx = table.find(allBagEquipData, function(cur)
        return cur.uuid == equipData.uuid
    end)
    if info then
        allBagEquipData[idx] = equipData
    end
end
---------------------------------------------------------------------------------------------
--  touchLoaclXmlData -- 将本地数据添加进服务器返回的数据中                                                              
---------------------------------------------------------------------------------------------
--  入参： 
--       名称       	| 类型      | 注释 
--       dataArr        | equip     | 装备数据结构，参考 reqData 内
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:touchLoaclXmlData(dataArr)
	if not table.isNilOrEmpty(dataArr) then
        local groupXmlData = luaXmlController:getGroupByKey('luaxml_pve_equipment')
        for k,equipData in ipairs(dataArr) do
            equipData._xmlData = groupXmlData and clone(groupXmlData[equipData.configId]) or nil
        end
    end
end
---------------------------------------------------------------------------------------------
-- clearBagEquipDataByUuid -- 清除背包中的装备
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:clearBagEquipDataByUuid(equip)
    if not equip then
        return
    end
    local uuid = equip.uuid
    local allBagEquipData = self.pveEquipMgr:getEquipModel():getBagData()
    local info, idx = table.find(allBagEquipData, function(cur)
        return cur.uuid == tostring(uuid)
    end)
    if info then
        table.remove(allBagEquipData, idx)
    end
end
---------------------------------------------------------------------------------------------
-- clearWearEquipDataByType -- 通过type清除卸下穿着的装备
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:clearWearEquipDataByType(equipType)
    local allWearEquipData = self.pveEquipMgr:getEquipModel():getWearEquipmentData()
    local info, idx = table.find(allWearEquipData, function(cur)
        return cur._xmlData.type == tostring(equipType)
    end)
    if info then
        table.remove(allWearEquipData, idx)
    end
end
---------------------------------------------------------------------------------------------
-- addOneWearEquipData -- 添加一个穿戴数据
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:addOneWearEquipData(equipData)
    local query = self.pveEquipMgr:getEquipQuery()
    local allWearEquipData = query:getCurWearEquipData()
    if table.isNilOrEmpty(allWearEquipData) then
        local model = self.pveEquipMgr:getEquipModel()
        model:setWearEquipmentData({equipData})
    else
        local curEquip, curIdx = query:getWearEquipByType(equipData._xmlData.type)
        if curEquip then
            table.remove(allWearEquipData, curIdx)
        end
        table.insert(allWearEquipData, equipData)
    end
end
---------------------------------------------------------------------------------------------
-- fireEvent -- 处理C调用lua
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:fireEvent(newKey, dict)
	if newKey == "checkPveEquipmentId" then
        local equipId = dict:valueForKey("equipId"):getCString()
        local prop = luaXmlController:getPropDictByIdGroup('luaxml_pve_equipment',equipId)
        if not table.isNilOrEmpty(prop) then
            dict:setObject(CCBool:create(true), "isPveEquip")
        end
    elseif newKey == "refreshPveEquipmentData" then
        self:reqData()
	end
end
--推送装备损坏列表 装备uuid列表
function PveEquipmentCommond:onPushPVEEquipmentDamaged(data)
    if table.isNilOrEmpty(data.uuidArr) then
        return
    end
    --弹出
    local euipmentData = {}
    local allBagEquipData = self.pveEquipMgr:getEquipModel():getWearEquipmentData()
    for i,v in ipairs(data.uuidArr) do
        local info, idx = table.find(allBagEquipData, function(cur)
              return cur.uuid == v
        end)
        if info then
           if info.useTimes then
              local maxdurability = info._xmlData.durability
              info.useTimes = maxdurability or 0
           end
           table.insert(euipmentData,info)
        end
    end
    local dataDiscard = {infos = euipmentData,title = getLang("52631056"),desc = getLang("52631055")}
    local view = Drequire("game.PVE2023.PveBag.PveDiscardListView"):create(dataDiscard,5,"PveDiscardListView.ccbi")
    if view then
        PopupViewController:addPopupView(view)
    end
end
---------------------------------------------------------------------------------------------
-- reqSelectDeleteColor -- 请求设置快捷删除选择颜色
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:reqSelectDeleteColor(color)
    self:setSelectDeleteColor(color)
    gNotifierCenter:trigger(PveEquipmentEvents.ON_SELECT_DELETE_COLOR)
end
---------------------------------------------------------------------------------------------
-- setSelectDeleteColor -- 设置快捷删除选择颜色
---------------------------------------------------------------------------------------------
function PveEquipmentCommond:setSelectDeleteColor(color)
    self.pveEquipMgr:getEquipModel():setCurSelectDelColor(color)
end
return PveEquipmentCommond
