local DragonGarrisonView = class("DragonGarrisonView",function ( )
	return PopupBaseView:create()
end)
DragonGarrisonView.__index = DragonGarrisonView

function DragonGarrisonView:create()
	local view = DragonGarrisonView.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonGarrisonView_ui"):create(view)
	if view:initView() then
		return view
	end
end

function DragonGarrisonView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	--获取数据，处理
	self:refreshView()	
	return true
end

function DragonGarrisonView:refreshView( )
	--self.ui.m_shopListView
	self.m_data = {}

    local obtainDragon = {}
    local uuidTbl = DragonController:call("getDragonTotalUuid")
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil then
            local baseId = dragonInfo:call("getBaseId")
            local order = dragonInfo:call("getOrder")
            obtainDragon[baseId] = 1
            self.m_data[#self.m_data + 1] = { uuid = uuidTbl[i], baseId = baseId, obtain = 1, order = order}
        end
    end

    --未获取
    -- local dragonTotalVec = CCCommonUtilsForLua:getGroupByKey("dragon_base")
    -- if dragonTotalVec ~= nil then
    --     for k,v in pairs(dragonTotalVec) do
    --         local isOn = CCCommonUtilsForLua:call("isPropOnById", tostring(k))
    --         if isOn and obtainDragon[k] == nil then
    --             local order = tonumber(CCCommonUtilsForLua:call("getPropById", k, "order"))
    --             self.m_data[#self.m_data + 1] = { uuid = "", baseId = k, obtain = 0, order = order, baseInfo = v}
    --         end
    --     end
    -- end

    --是否获得 闲置中>装备中 品质 等级
    function sort(a,b)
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
function DragonGarrisonView:onEnter()
    self:setTitleName(getLang("4200138"))
	local function refresh()
		self:refreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.DragonGarrisonView.refresh")
end

function DragonGarrisonView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.DragonGarrisonView.refresh")
end


function DragonGarrisonView:onBackBtn()
	self:closeSelf()
end



return DragonGarrisonView