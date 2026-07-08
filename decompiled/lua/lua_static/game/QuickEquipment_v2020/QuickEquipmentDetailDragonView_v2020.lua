--[[
    QuickEquipmentDetailDragonView_v2020
    一键切换 - 驻守龙
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailDragonView_v2020 = class("QuickEquipmentDetailDragonView_v2020",function ( )
	return cc.Layer:create()
end)

function QuickEquipmentDetailDragonView_v2020:create(param)
	local view = QuickEquipmentDetailDragonView_v2020.new()
	Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailDragonView_v2020_ui"):create(view)
	if view:initView(param) then
		return view
	end
end

function QuickEquipmentDetailDragonView_v2020:initView(param)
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

	return true
end

function QuickEquipmentDetailDragonView_v2020:refreshView( )
	self.m_data = {}

    local uuidTbl = DragonController:call("getDragonTotalUuid")
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil and dragonInfo:call("getState")~=DragonState.Hatching and dragonInfo:call("getState")~=DragonState.Hatched and dragonInfo:call("getState")~=DragonState.UnActive then
            local baseId = dragonInfo:call("getBaseId")
            local order = dragonInfo:call("getOrder")
            self.m_data[#self.m_data + 1] = { uuid = uuidTbl[i], baseId = baseId, order = order, parentView = self}
        end
    end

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

function QuickEquipmentDetailDragonView_v2020:onShow()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailDragonView_v2020:checkChanged()
    return self.m_saveDragonUuid ~= self.m_dragonUuid
end

function QuickEquipmentDetailDragonView_v2020:onEnter()
	local function refresh()
		self:refreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonView_v2020:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonView_v2020:reset()
    self.m_dragonUuid = ""
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailDragonView_v2020:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveDragonData(self.m_dragonUuid)
        self.m_saveDragonUuid = self.m_dragonUuid
        self.saveBtn:setEnabled(false)
        -- CCSafeNotificationCenter:postNotification("QuickEquipment_saveData")
    end
end

return QuickEquipmentDetailDragonView_v2020