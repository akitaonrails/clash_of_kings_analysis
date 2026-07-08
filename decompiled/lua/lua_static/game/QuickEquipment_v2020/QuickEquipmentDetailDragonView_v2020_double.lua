--[[
    QuickEquipmentDetailDragonView_v2020_double
    一键切换 - 驻守龙
]]
local DragonColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailDragonView_v2020_double = class("QuickEquipmentDetailDragonView_v2020_double",function ( )
	return cc.Layer:create()
end)

function QuickEquipmentDetailDragonView_v2020_double:create(param)
	local view = QuickEquipmentDetailDragonView_v2020_double.new()
	Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailDragonView_v2020_double_ui"):create(view)
	if view:initView(param) then
		return view
	end
end

function QuickEquipmentDetailDragonView_v2020_double:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    --获取数据，处理
    self.viewSize = param.viewSize
    self.dragonInfo = param.heroInfo
    self.saveBtn = param.saveBtn

    self:setContentSize(self.viewSize)
    self:setPositionY(self.viewSize.height)

    self.m_dragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingDragonData()) or ""
    self.m_saveDragonUuid = self.m_dragonUuid

    self.m_buildDragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingBuildDragonData()) or ""
    self.m_saveBuildDragonUuid = self.m_buildDragonUuid

	return true
end


-- DragonState = { -- 龙状态
--     UnActive = 0, -- 未激活
--     Hatching = 1, -- 孵化中
--     Hatched = 2, -- 孵化完成
--     Normal = 3, -- 正常状态
-- }

function QuickEquipmentDetailDragonView_v2020_double:refreshView( )
	self.m_data = {}

    local uuidTbl = DragonController:call("getDragonTotalUuid")
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil and dragonInfo:call("getState")~=DragonState.Hatching 
        and dragonInfo:call("getState")~=DragonState.Hatched 
        and dragonInfo:call("getState")~=DragonState.UnActive 
        then

            local baseId = dragonInfo:call("getBaseId")
            if baseId ~= "" then
                local order = dragonInfo:call("getOrder")
                self.m_data[#self.m_data + 1] = { uuid = uuidTbl[i], baseId = baseId, order = order, parentView = self}
            end 
        end
    end

    self.ui.m_shouhuImg:setVisible(false)
    self.ui.m_shouchengImg:setVisible(false)
    self.ui.m_shouhuColorSprite:setVisible(false)
    self.ui.m_shouchengColorSprite:setVisible(false)

    if self.m_dragonUuid ~= "" then 
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_dragonUuid)
        local picName = dragonInfo:call("getHeadPic")
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if (sf) then
            self.ui.m_shouhuImg:setVisible(true)
            self.ui.m_shouhuImg:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
        end

        --切换底色
        local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color"))
        local sprBG = DragonColor[color+1]
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
        if sf then
            self.ui.m_shouhuColorSprite:setVisible(true)
            self.ui.m_shouhuColorSprite:setSpriteFrame(sf)
            self.ui.m_shouhuColorSprite:setScale(1.1)
        end
    end

    if self.m_buildDragonUuid ~= "" then 
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_buildDragonUuid)
        local picName = dragonInfo:call("getHeadPic")
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if (sf) then
            self.ui.m_shouchengImg:setVisible(true)
            self.ui.m_shouchengImg:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
        end

        --切换底色
        local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color"))
        local sprBG = DragonColor[color+1]
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
        if sf then
            self.ui.m_shouchengColorSprite:setVisible(true)
            self.ui.m_shouchengColorSprite:setSpriteFrame(sf)
            self.ui.m_shouchengColorSprite:setScale(1.1)
        end
    end

    self.ui.m_shouhuLabel:setString( getLang("550073") ) --550073=驻守龙
    self.ui.m_shouchengLabel:setString( getLang("52512720") ) --52512720=护城龙

    --是否获得 闲置中>装备中 品质 等级
    local function sort(a,b)
        local a_dragonInfo = DragonController:call("getDragonInfoByUuid", a.uuid)
        local b_dragonInfo = DragonController:call("getDragonInfoByUuid", b.uuid)
        if a_dragonInfo ~= nil and b_dragonInfo ~= nil then
            local a_state = a_dragonInfo:call("getState")
            local b_state = b_dragonInfo:call("getState")
            local a_level = tonumber(a_dragonInfo:call("getLevel"))
            local b_level = tonumber(b_dragonInfo:call("getLevel"))
            if a_level == b_level then
                return tonumber(a_state) > tonumber(b_state)
            else
                return a_level > b_level
            end
        end
        return a.order < b.order
    end
    table.sort(self.m_data, sort)
    self.ui:setTableViewDataSource("m_ListView", self.m_data)
end

function QuickEquipmentDetailDragonView_v2020_double:onShow()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailDragonView_v2020_double:checkChanged()
    return self.m_saveDragonUuid ~= self.m_dragonUuid or self.m_saveBuildDragonUuid ~= self.m_buildDragonUuid
end

function QuickEquipmentDetailDragonView_v2020_double:onEnter()
	local function refresh()
		self:refreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonView_v2020_double:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonView_v2020_double:reset()
    -- self.m_dragonUuid = ""
    -- if self:checkChanged() then
    --     self.saveBtn:setEnabled(true)
    -- end
    self.m_dragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingDragonData()) or ""
    self.m_saveDragonUuid = self.m_dragonUuid

    self.m_buildDragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingBuildDragonData()) or ""
    self.m_saveBuildDragonUuid = self.m_buildDragonUuid

    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
    
     self.saveBtn:setEnabled(false)
    -- self:onCancelActiveBuildClick()
    -- self:onCancelActiveClick()
end

function QuickEquipmentDetailDragonView_v2020_double:saveData()
    if self:checkChanged() then
        if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
            QuickEquipmentController_v2020.getInstance():saveBuildDragonData(self.m_dragonUuid, self.m_buildDragonUuid)
            self.m_saveBuildDragonUuid = self.m_buildDragonUuid
        else
            QuickEquipmentController_v2020.getInstance():saveDragonData(self.m_dragonUuid)
        end
        self.m_saveDragonUuid = self.m_dragonUuid
        self.saveBtn:setEnabled(false)
        -- CCSafeNotificationCenter:postNotification("QuickEquipment_saveData")
    end
end

--取消守护龙
function QuickEquipmentDetailDragonView_v2020_double:onCancelActiveClick()
    if self.m_dragonUuid == "" then
        return
    end

    self.m_dragonUuid = ""
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    else
        self.saveBtn:setEnabled(false)
    end
    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

--取消守城龙
function QuickEquipmentDetailDragonView_v2020_double:onCancelActiveBuildClick()
    if self.m_buildDragonUuid == "" then
        return
    end

    self.m_buildDragonUuid = ""
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    else
        self.saveBtn:setEnabled(false)
    end
    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

return QuickEquipmentDetailDragonView_v2020_double