--[[ 
	祷告礼堂-强化界面
 ]]
local Glory6Manager = require("game.Glory6.Glory6Manager")
local Glory6StrengthenView = class("Glory6StrengthenView", function()
        return PopupBaseView:create()
    end
)
Glory6StrengthenView.__index = Glory6StrengthenView

local armySkillNum = 4
local Army_Cell_Height = 360
local Army_Cell_Width = 180
local column = 4 -- cell列数
local dataList = {} -- cell数据列表
local nowArmyList = {} -- cell数据列表 

local Glory6NewArmyCommand = Drequire("game.Glory6.Glory6NewArmyCommand")
------------------------------------------ Glory6StrengthenView Start --------------------------------------------

function Glory6StrengthenView:create()
	local view = Glory6StrengthenView.new()
	Drequire("game.Glory6.Glory6StrengthenView_ui"):create(view, 4)
	if view:initView() == false then
		return nil
	end
  	return view
end

function Glory6StrengthenView:initView()
    if FunOpenController:isUnlock("fun_enhance", true) == false then
        return false
    end
	LuaController:call("doResourceByCommonIndex", 305, true)
	LuaController:call("doResourceByCommonIndex", 7, true)
	LuaController:call("doResourceByCommonIndex", 8, true)
	LuaController:call("doResourceByCommonIndex", 310, true)
	LuaController:call("doResourceByCommonIndex", 204, true)
	LuaController:call("doResourceByCommonIndex", 100, true)

	if DynamicResourceController2:call("checkDynamicResource", "glory6") == false or CCLoadSprite:call("loadDynamicResourceByName", "glory6") == false then
		LuaController:flyHint("", "", getLang("E100091"))
		return false
	end

	local show_type =  55
	local itemList = LiBaoController.getInstance():getExchangeListByShowType(show_type)
    if #itemList > 0 then
        local advNode = require("game.LiBao.LuaGoldExchangeAdView").new(show_type, true)
        if (advNode) then
            self.ui.m_adBaseNode:addChild(advNode, 1)
            local height = 115
            local size = self.ui.m_infoList:getContentSize()
            self.ui.m_infoList:setContentSize(cc.size(size.width, size.height - height))
        end
    else
    	self.ui.m_adBaseNode:setVisible(false)
	end
		
	--祷告祝福开关
	if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_bless") then        
		self.ui.m_blessNode:setVisible(true)
	else
		self.ui.m_blessNode:setVisible(false)
		self.ui.m_infoList:setPositionY(10)		
		local infoSize = self.ui.m_infoList:getContentSize()
		self.ui.m_infoList:setContentSize(cc.size(infoSize.width,infoSize.height + 200))
	end
    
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
		touchif:call("setTouchEnabled", true)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self:generateData()
    return true
end

function Glory6StrengthenView:initTableView()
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

function Glory6StrengthenView:generateData(  )
	dataList = {}
	local xmlData = CCCommonUtilsForLua:getGroupByKey("arms")
   -- dump(xmlData,"Glory6StrengthenView arms")
    for k,v in pairs(xmlData) do
		if v.new_skill and v.new_skill ~= "" and v.new_skill ~= "0" and v.arms_remould ~= "1" then
			if (not CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms")) and (v.id=='107011' or v.id=='107410' or v.id=='107211' or v.id=='107311') then
			elseif not Glory6Manager.isNightArmy(v.id) then -- 永夜兵不出现在祷告礼堂
				local dataSkill = {}
				dataSkill.id = v.id
				dataSkill.new_skill = v.new_skill
				table.insert( dataList, dataSkill ) 
			end
    	end
    end
   	--dump(dataList,"Glory6StrengthenView dataList")
   	function sortDataList(a,b)

   		--[[排序优先级：解锁 > 等级 > 步骑弓车--]]
   		local type_a = tonumber(CCCommonUtilsForLua:call("getPropById", a.id, "arm"))
   		local type_b = tonumber(CCCommonUtilsForLua:call("getPropById", b.id, "arm"))

   		--需求改了，修改排序规则为：等级 > 步骑弓车
   		-- if Glory6Manager.checkIsUnLock(a.id) or Glory6Manager.checkIsUnLock(b.id) then --a或b未解锁
   		-- 	return not Glory6Manager.checkIsUnLock(a.id)
   		-- end
   		local level_a = tonumber(CCCommonUtilsForLua:call("getPropById", a.id, "level"))
   		local level_b = tonumber(CCCommonUtilsForLua:call("getPropById", b.id, "level"))
   		if level_a == level_b then
   			return type_a < type_b
   		else
   			return level_a > level_b
   		end
   	end
   	table.sort(dataList,sortDataList)
	local cmd = Drequire("game.command.Glory6StrengthenInfoCmd").create()
	cmd:send()
end

function Glory6StrengthenView:refreshView()
	if #dataList < 1 or not Glory6Manager.armyData then
		return
	end

    self.m_tableView:reloadData()
    if self.offset then
        self.m_tableView:setContentOffset(self.offset)
    end

    self:updateBlessBuffInfo()
end

function Glory6StrengthenView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #dataList then
        return nil
    end

    local data = dataList[idx]

	local grid = tab:dequeueGrid()
	if grid ~= nil then
		grid:setDataNew(idx, data, self.ui.m_infoList, 1)
	else
	 	grid = Drequire("game.Glory6.Glory6StrengthenHeadCell"):create(idx, data, self.ui.m_infoList, 1)
	end

	return grid
end

function Glory6StrengthenView:numberOfCellsInTableView(tab)
    return math.ceil(#dataList/4)
end

function Glory6StrengthenView:numberOfGridsInCell( tab )
    return 4
end

function Glory6StrengthenView:cellSizeForTable(tab, idx)
    return 160, 360
end


function Glory6StrengthenView:updateBlessBuffInfo()
	local FontColorType = {
		[1]=cc.c3b(255,255,255),--白
		[2]=cc.c3b(132,233,170),--绿
		[3]=cc.c3b(61,164,198),--蓝
		[4]=cc.c3b(156,100,174),--紫
		[5]=cc.c3b(208,124,68),--橙
		[6]=cc.c3b(236,220,170),--金
	}
	--祝福数据
	if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_bless") then
		if Glory6Manager.blessBuffId and Glory6Manager.blessBuffId ~= "" and Glory6Manager.blessBuffValue and Glory6Manager.blessBuffValue > 0 then
			local dialog = CCCommonUtilsForLua:getPropByIdGroup("intensify_pray_type",Glory6Manager.blessBuffId,"dialog_id")			
			self.ui.m_blessBuff:setString(getLang("9711212")..getLang(dialog,Glory6Manager.blessBuffValue))
			local quality = CCCommonUtilsForLua:getPropByIdGroup("intensify_pray_type",Glory6Manager.blessBuffId,"color") or "1"
			local color = FontColorType[tonumber(quality)]
			self.ui.m_blessBuff:setColor(color)
		else
			self.ui.m_blessBuff:setString("")
		end
		if Glory6Manager.blessCost then
			self.ui.m_blessCost:setString(Glory6Manager.blessCost)
		end
		self.ui.m_redPointSpr:setVisible(false)
		if Glory6Manager.blessCount then
			self.ui.m_blessTimes:setString(getLang("9711211",Glory6Manager.blessCount))			
			if Glory6Manager.blessCount == 0 then
				self.ui.m_blessBtn:setEnabled(false)
			else
				self.ui.m_blessBtn:setEnabled(true)
			end
			if Glory6Manager.blessCount > 0 and Glory6Manager.blessCost == 0 then
				self.ui.m_redPointSpr:setVisible(true)
			end
		end
	end
end

function Glory6StrengthenView:onEnter()
    -- Dprint("Glory6StrengthenView:onEnter")
    self:refreshView()
	self = tolua.cast(self, "PopupBaseView")
	self:setTitleName(getLang("5000007"))	--5000007=祷告礼堂
	
	local t = tolua.cast(self, "cc.Node")
	local function onRefresh( ref )
		local params = tolua.cast(ref, "CCDictionary")
		local tbl = dictToLuaTable(params)
		-- dump(tbl,"onRefresh tbl")
		Glory6Manager.RefreshArmyData(tbl.skillInfos,tbl.count)
		self:refreshView()
	end
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_strengthen_info")

	local function onRefreshLevel( ref )
		self:refreshView()
	end
	local handler2 = t:registerHandler(onRefreshLevel)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "Glory6_strengthen_ChangeData")

	local function refreshBlessInfo( ref )
		self.ui.m_particleNode:removeAllChildren()
		local params = {}
		params.parNode = self.ui.m_particleNode
		params.isClearBeforeAdd = true
		params.tblParticles = {"sp_Extraction_4"}
		params.tblPositions= {cc.p(0,0)}
		createParticles(params)
		self:updateBlessBuffInfo()		
	end
	local handler3 = t:registerHandler(refreshBlessInfo)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "Glory6_strengthen_bless")

	-- self:initCard()
end

function Glory6StrengthenView:onExit()
    self.offset = self.m_tableView:getContentOffset()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_strengthen_info")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_strengthen_ChangeData")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_strengthen_bless")
end

function Glory6StrengthenView:onTouchBegan(x, y)
	return false
end

function Glory6StrengthenView:onTouchMoved(x, y)
end

function Glory6StrengthenView:onTouchEnded(x, y)
end

function Glory6StrengthenView:onClickTip( )
	local view = Drequire("game.Glory6.Glory6StrengthenBlessInfoView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function Glory6StrengthenView:onClickBless( )
	--9711235
	local function confirm()
		Glory6NewArmyCommand:reqChangeBlessBuff()
		self.ui.m_blessBtn:setEnabled(false)
	end
	if Glory6Manager.blessBuffValue and Glory6Manager.blessBuffValue > 0 then
		YesNoDialog:show(getLang("9711235"), confirm)
	else
		confirm()
	end
	
end

function Glory6StrengthenView:initCard()
	-- 特权周卡
	self.ui.m_statusCard:setVisible(true)

    self.ui.m_statusCardSpr:stopAllActions()
    self.ui.m_statusCardSpr:setPosition(ccp(0, 0))
    self.ui.m_statusCardSpr:setRotation(22.5)
    local dt = 2.0
    local rt1 = cc.RotateBy:create(dt * 0.5, -7.5)
    local rt2 = cc.RotateBy:create(dt * 0.5, 15)
    local rt3 = cc.RotateBy:create(dt * 0.5, -7.5)
    local sequence = cc.Sequence:create(rt1, rt2, rt3)
    local action = cc.RepeatForever:create(sequence)
	self.ui.m_statusCardSpr:runAction(action)

	self.ui.m_statusCardName:setString(_lang("301148"))
end

function Glory6StrengthenView:onStatusCardBtn()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
		CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
		local power = MonthCardController.getInstance():getMonthPower()
		local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardAllPropertyView"):create(1, atoi(power.level))
		PopupViewController:addPopupView(view)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
end


return Glory6StrengthenView
