local Glory6Manager = require("game.Glory6.Glory6Manager")

local Glory6SkillChangeView = class("Glory6SkillChangeView", function()
        return PopupBaseView:create()
    end
)
Glory6SkillChangeView.__index = Glory6SkillChangeView

local armySkillNum = 4
local Army_Cell_Height = 360
local Army_Cell_Width = 180
local column = 4 -- cell列数
local dataList = {} -- cell数据列表
local nowArmyList = {} -- cell数据列表 


function Glory6SkillChangeView:create()
	local view = Glory6SkillChangeView.new()
	Drequire("game.Glory6.Glory6StrengthenView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function Glory6SkillChangeView:initView()
    if FunOpenController:isUnlock("fun_transfer", true) == false then
        return false
    end
	LuaController:call("doResourceByCommonIndex", 305, true)
	LuaController:call("doResourceByCommonIndex", 7, true)
	LuaController:call("doResourceByCommonIndex", 8, true)
	LuaController:call("doResourceByCommonIndex", 310, true)
	LuaController:call("doResourceByCommonIndex", 204, true)
	LuaController:call("doResourceByCommonIndex", 100, true)
	self.ui.m_blessNode:setVisible(false)
	self.ui.m_infoList:setPositionY(10)		
	local infoSize = self.ui.m_infoList:getContentSize()
	self.ui.m_infoList:setContentSize(cc.size(infoSize.width,infoSize.height + 200))
	if DynamicResourceController2:call("checkDynamicResource", "glory6") == false or CCLoadSprite:call("loadDynamicResourceByName", "glory6") == false then
		LuaController:flyHint("", "", getLang("E100091"))
		return false
	end
    self.ui.m_adBaseNode:setVisible(false)
    
    self:initTableView()

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)
        else  
            return self:onTouchEnded(x, y)
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self:generateData()

    local cmd = require("game.command.Glory6StrengthenInfoCmd").create()
    cmd:send()
    return true
end

function Glory6SkillChangeView:initTableView()
    local delegate = {
        gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end,
        numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end,
        numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end,
        gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end,
    }

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(10, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))

    self.ui.m_blessBtn:setEnabled(false)
end

function Glory6SkillChangeView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #dataList then
        return nil
    end

    local data = dataList[idx]

	local grid = tab:dequeueGrid()
	if grid ~= nil then
		grid:setDataNew(idx, data, self.ui.m_infoList, 2)
	else
	 	grid = Drequire("game.Glory6.Glory6StrengthenHeadCell"):create(idx, data, self.ui.m_infoList, 2)
	end

	return grid
end

function Glory6SkillChangeView:numberOfCellsInTableView(tab)
    return math.ceil(#dataList/4)
end

function Glory6SkillChangeView:numberOfGridsInCell( tab )
    return 4
end

function Glory6SkillChangeView:cellSizeForTable(tab, idx)
    return 160, 360
end


function Glory6SkillChangeView:generateData()
	local xmlData = CCCommonUtilsForLua:getGroupByKey("arms")
  	dataList = {}
    for k,v in pairs(xmlData) do
    	if v.new_skill and v.new_skill ~= "" and v.new_skill ~= "0" and v.arms_remould ~= "1" then
				if (not CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms")) and (v.id=='107011' or v.id=='107410' or v.id=='107211' or v.id=='107311') then
				elseif not Glory6Manager.isNightArmy(v.id) then -- 永夜兵不出现在祷告礼堂
					local dataSkill = {}
					dataSkill.id = v.id
					dataSkill.new_skill = v.new_skill
					local level = tonumber(CCCommonUtilsForLua:call("getPropById", v.id, "level"))
					dataSkill.level = level
					table.insert(dataList, dataSkill)
				end
    	end
    end
   	function sortDataList(a,b)

   		local type_a = tonumber(CCCommonUtilsForLua:call("getPropById", a.id, "arm"))
   		local type_b = tonumber(CCCommonUtilsForLua:call("getPropById", b.id, "arm"))
   		--排序规则为：等级 > 步骑弓车
   		-- if Glory6Manager.checkIsUnLock(a.id) or Glory6Manager.checkIsUnLock(b.id) then --a或b未解锁
   		-- 	return not Glory6Manager.checkIsUnLock(a.id)
   		-- end
   		local level_a = a.level
   		local level_b = b.level
   		if level_a == level_b then
   			return type_a < type_b
   		else
   			return level_a > level_b
   		end
   	end
   	table.sort(dataList,sortDataList)
end

function Glory6SkillChangeView:refreshView( )
	if #dataList < 1 then
		return
	end

    self.m_tableView:reloadData()
end

function Glory6SkillChangeView:onEnter()
    UIComponent:call("showPopupView", 4)
    -- MyPrint("Glory6SkillChangeView:onEnter")
    self = tolua.cast(self, "PopupBaseView")
    self:setTitleName(getLang("101726"))
    local t = tolua.cast(self, "cc.Node")
    local function onRefresh( ref )
        self:refreshView()
    end
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_soldier_skill_info")

    local function onRefreshLevel( ref )
        self:refreshView()
    end
    local handler2 = t:registerHandler(onRefreshLevel)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "Glory6_skillInfo_change")
end

function Glory6SkillChangeView:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_soldier_skill_info")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_skillInfo_change")
end

function Glory6SkillChangeView:onTouchBegan(x, y)
	return false
end

function Glory6SkillChangeView:onTouchMoved(x, y)
	-- body
end
function Glory6SkillChangeView:onTouchEnded(x, y)
	-- body
end

return Glory6SkillChangeView