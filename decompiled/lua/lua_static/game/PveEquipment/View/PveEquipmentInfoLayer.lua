---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备展示layer类，可装备或卸下
---------------------------------------------------------------------------------------------
local PveEquipmentInfoLayer = class("PveEquipmentInfoLayer", cc.Layer)
local INOF_LAYER_MODE = {
    MODE_COMPARE = 1,   --对比模式
    MODE_TAKEOFF = 2,   --卸下装备
    MODE_PUTON = 3,     --穿着装备
    MODE_INFO = 4,      --信息展示
}
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:ctor(params)
    CCLoadSprite:doResourceByCommonIndex(3,true)
    utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentInfoLayer.ccbi",0,nil,true,{
        "onClickPutOn", "onClickTakeOff", "onClickDiscard", "onClickLock"
    })
    self.m_equipCommond = PveEquipmentMgr.getInstance():getEquipCommod()
    self.m_equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
    self.m_equipUtils = PveEquipmentMgr.getInstance():getEquipUtils()
	self:initView(params)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:initView(data)
    self:initStaticTxt()
    self.oriPos1 = ccp(self.ui.m_baseNode1:getPosition())
    self.oriPos2 = ccp(self.ui.m_baseNode2:getPosition())
    self.m_data = data
    -- 默认只展示信息
    self.m_mode = INOF_LAYER_MODE.MODE_INFO
    if data.inEquipType then
        self.m_mode = INOF_LAYER_MODE.MODE_TAKEOFF
        self.m_wearEquipData = self.m_equipQuery:getWearEquipByType(data.inEquipType)
    elseif data.uuid then
        local equipData = self.m_equipQuery:getWearEquipByType(data._xmlData.type)
        if equipData then
            self.m_wearEquipData = equipData
            self.m_mode = INOF_LAYER_MODE.MODE_COMPARE
        else
            self.m_mode = INOF_LAYER_MODE.MODE_PUTON
        end
    end
    self:refreshView()
	return true
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化页面label与button
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_TittleTxt1, getLang('190008')},
        {self.ui.m_TittleTxt2, getLang('10200321')},
        {self.ui.m_baseTxt1, getLang('114329')},
        {self.ui.m_baseTxt2, getLang('114329')},
        {self.ui.m_speTxt1, getLang('114330')},
        {self.ui.m_speTxt2, getLang('114330')},
        {self.ui.m_speNone1, getLang('52630292')},
        {self.ui.m_speNone2, getLang('52630292')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnDiscard, getLang('52630276')},
        {self.ui.m_btnPutOn, getLang('190008')},
        {self.ui.m_btnTakeOff, getLang('190009')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新页面
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:refreshView()
    local mode = self.m_mode
    if mode == INOF_LAYER_MODE.MODE_INFO then   -- 只展示信息
        self.ui.m_baseNode1:setVisible(false)
    elseif mode == INOF_LAYER_MODE.MODE_COMPARE then    -- 对比当前穿着的装备
        self.ui.m_btnTakeOff:setVisible(false)
        self:setPanel1(self.m_data)
        self:setPanel2(self.m_wearEquipData)
    elseif mode == INOF_LAYER_MODE.MODE_TAKEOFF then    -- 点击穿着的装备
        self.ui.m_baseNode2:setVisible(false)
        self.ui.m_btnPutOn:setVisible(false)
        self.ui.m_btnDiscard:setVisible(false)
        self:setPanel1(self.m_wearEquipData)
    elseif mode == INOF_LAYER_MODE.MODE_PUTON then      -- 无穿着的装备时，点击装备
        self.ui.m_baseNode2:setVisible(false)
        self.ui.m_btnTakeOff:setVisible(false)
        self:setPanel1(self.m_data)
    end   
end

---------------------------------------------------------------------------------------------
-- hideBtns -- 隐藏按钮
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:isBtnsVisible(isVisible)
    self.ui.m_btnDiscard:setVisible(isVisible)
    self.ui.m_btnPutOn:setVisible(isVisible)
    self.ui.m_btnTakeOff:setVisible(isVisible)
end
---------------------------------------------------------------------------------------------
-- onClickPutOn -- 点击穿装备按钮
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:onClickPutOn()
    if self.m_wearEquipData then
        self.m_equipCommond:reqPveEquipReplace(self.m_wearEquipData.uuid, self.m_data.uuid)
    else
        self.m_equipCommond:reqWearPveEquip(self.m_data.uuid)
    end
end
---------------------------------------------------------------------------------------------
-- onClickTakeOff -- 点击脱下装备按钮
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:onClickTakeOff()
    self.m_equipCommond:reqPveEquipTakeOff(self.m_wearEquipData.uuid)
end
---------------------------------------------------------------------------------------------
-- onClickDiscard -- 点击丢弃装备按钮
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:onClickDiscard()
    local function doDeleteEquip()
        self.m_equipCommond:reqPveEquipDiscard(self.m_data.uuid)
    end
    local warningTips = getLang('52630277')
    YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doDeleteEquip), getLang("confirm"), nil, getLang("cancel_btn_label"))
end
---------------------------------------------------------------------------------------------
-- trySetOffset -- 根据父节点位置，调整当前装备展示位移
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:trySetOffset(inViewLeft)
    if self.m_mode ~= INOF_LAYER_MODE.MODE_COMPARE and not inViewLeft then
        self.ui.m_baseNode1:setPosition(self.oriPos2)
    end
end
--锁定解锁
function PveEquipmentInfoLayer:onClickLock()
  
    if self.m_data.lock then
        local pArr = CCArray:create()
        pArr:addObject(CCString:create(self.m_data.uuid))
        
        if self.m_data.lock == "1" then
            --锁的状态，发送解锁
            self.m_equipCommond:reqPveEquipUnlockBatch(pArr)
        else
            --发送锁住
            self.m_equipCommond:reqPveEquipLockBatch(pArr)
        end
    end
  
end
---------------------------------------------------------------------------------------------
-- setPanel1 -- 设置左侧页面
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:setPanel1(equipData)
    local xmlData = equipData._xmlData
    local nameTxt = string.join('',getLang(xmlData.name), ' Lv.', xmlData.level_limit)
    self.ui.m_equipName1:setString(nameTxt) 
    if PVEDataCtl:getLevel() >= atoi(xmlData.level_limit) then
        self.ui.m_equipName1:setColor(ccc3(236,220,170))
    end
    self.ui.m_equipPower1:setString(getLang(52248355,CC_CMDITOA(atoi((equipData.power)))))
    self.ui.m_itemNode1:addChild(self.m_equipUtils.createPveEquipIcon(equipData.configId, 55,equipData.useTimes))

    local attriTbl = string.splitNSep(xmlData.basic_attribute,"|;")
    local compareBaseAttriMap = {}
    if self.m_mode == INOF_LAYER_MODE.MODE_COMPARE then
        local compareAttriTbl = string.splitNSep(self.m_wearEquipData._xmlData.basic_attribute,"|;")
        if not table.isNilOrEmpty(compareAttriTbl) then
            for _,v in ipairs(compareAttriTbl) do
                compareBaseAttriMap[v[1]] = v[2]
            end
        end
    end
    if not table.isNilOrEmpty(attriTbl) then
        for k,v in ipairs(attriTbl) do
            local baseNode = self.ui["m_baseAtrri" .. k]
            baseNode:removeAllChildren()
            local attriNode = Drequire("game.PveEquipment.View.PveEquipmentInfoNode"):create(v)
            if self.m_mode == INOF_LAYER_MODE.MODE_COMPARE then
                attriNode:setCompareInfo(compareBaseAttriMap[v[1]])
            end
            baseNode:addChild(attriNode)
        end
    end

    local attriTbl = string.splitNSep(equipData.extraProperty,"|;")
    local compareSpeAttriMap = {}
    if self.m_mode == INOF_LAYER_MODE.MODE_COMPARE then
        local compareAttriTbl = string.splitNSep(self.m_wearEquipData.extraProperty,"|;")
        if not table.isNilOrEmpty(compareAttriTbl) then
            for _,v in ipairs(compareAttriTbl) do
                compareSpeAttriMap[v[1]] = v[2]
            end
        end
    end
    if not table.isNilOrEmpty(attriTbl) then
        for k,v in ipairs(attriTbl) do
            local speNode = self.ui["m_spe" .. k]
            if speNode then
                speNode:removeAllChildren()
                local attriNode = Drequire("game.PveEquipment.View.PveEquipmentInfoNode"):create(v)
                if self.m_mode == INOF_LAYER_MODE.MODE_COMPARE then
                    attriNode:setCompareInfo(compareSpeAttriMap[v[1]])
                end
                speNode:addChild(attriNode)
            end
        end
    else
        self.ui.m_speNone1:setVisible(true)
    end
    --锁展示
    local isWearing = self.m_equipQuery:checkEquipWearingByUuid( equipData.uuid)
    --穿戴的装备不展示锁
    self.ui.m_nodeLock:setVisible(equipData.lock and not isWearing )
    self.ui.m_sprLock:setVisible(equipData.lock  and equipData.lock == "1")
    self.ui.m_sprUnlock:setVisible(equipData.lock  and equipData.lock == "0")
    --锁定的装备穿戴按钮置灰
    self.ui.m_btnPutOn:setEnabled(equipData.lock and equipData.lock == "0")
end
---------------------------------------------------------------------------------------------
-- setPanel2 -- 设置右侧页面
---------------------------------------------------------------------------------------------
function PveEquipmentInfoLayer:setPanel2(equipData)
    local xmlData = equipData._xmlData
    local nameTxt = string.join('',getLang(xmlData.name), ' Lv.', xmlData.level_limit)
    self.ui.m_equipName2:setString(nameTxt) 
    self.ui.m_equipPower2:setString(getLang(52248355,CC_CMDITOA(atoi((equipData.power)))))
    self.ui.m_itemNode2:addChild(self.m_equipUtils.createPveEquipIcon(equipData.configId, 55,equipData.useTimes))

    local attriTbl = string.splitNSep(xmlData.basic_attribute,"|;")
    if not table.isNilOrEmpty(attriTbl) then
        for k,v in ipairs(attriTbl) do
            local baseNode = self.ui["m_secBaseAtrri" .. k]
            baseNode:removeAllChildren()
            local attriNode = Drequire("game.PveEquipment.View.PveEquipmentInfoNode"):create(v)
            baseNode:addChild(attriNode)
        end
    end

    local attriTbl = string.splitNSep(equipData.extraProperty,"|;")
    if not table.isNilOrEmpty(attriTbl) then
        for k,v in ipairs(attriTbl) do
            local speNode = self.ui["m_secSpe" .. k]
            if speNode then
                speNode:removeAllChildren()
                local attriNode = Drequire("game.PveEquipment.View.PveEquipmentInfoNode"):create(v)
                speNode:addChild(attriNode)
            end
        end
    else
        self.ui.m_speNone2:setVisible(true)
    end
end
return PveEquipmentInfoLayer
