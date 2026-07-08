--[[
	龙进阶面板
	2018.5.14	Awen
--]]


local DragonAdvancedStageView = class("DragonAdvancedStageView", function()
    return PopupBaseView:create()
end)
DragonAdvancedStageView.__index = DragonAdvancedStageView

local DragonConfig = require('game.NewDragon.DragonConfig')

------------------------------------------ DragonAdvancedStageView Start --------------------------------------------
function DragonAdvancedStageView.create( dragonUuid )
	local view = DragonAdvancedStageView.new()
	Drequire("game.NewDragon.DragonAdvancedStageView_ui"):create(view, 0)
	if view:initView( dragonUuid ) == false then
		return nil
	end
  	return view
end

function DragonAdvancedStageView:initView( dragonUuid )
	Dprint("DragonAdvancedStageView: dragonUuid="..dragonUuid)
	self.dragonUuid = dragonUuid

	local dragonInfo = DragonController:call("getDragonInfoByUuid", dragonUuid)
	if dragonInfo == nil then
		return false
	end

    self.baseId = dragonInfo:call("getBaseId")

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    -- 因为cell里会发此消息，放onEnter里会导致先发消息后注册
	registerScriptObserver(self, self.onDisableButton, "DragonAdvancedStageViewDisableButton")
	
    -- 标题
    self.ui.m_titleLabel:setString(getLang('4200015'))	--4200015=升阶任务
    -- 描述
    -- 4200022=上古巨龙，毁天灭地。所过之处，万物飞灰。\n\n巨龙血脉已经苏醒，完成升阶任务，激活至强战力，助您摧毁敌人！\n请注意：升阶任务一旦完成将无法恢复至未升阶状态
    self.ui.m_desLabel:setString(getLang('4200022'))
    -- 按钮
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_upButton, getLang("4200016"))	--4200016=立即升阶

    local requireConfig = DragonConfig:getConfig(self.baseId)
    if requireConfig then
    	Dprint('DragonAdvancedStageView:update unlock_resource', requireConfig.unlock_resource)		-- 200000;1|200001;1
    	local requireData = {}
    	local requireRes = string.split(tostring(requireConfig.unlock_resource), '|')
    	if requireRes then
    		for i,v in ipairs(requireRes) do
	    		local itemIdCount = string.split(v, ';')
	    		if itemIdCount and #itemIdCount>=2 then
		    		table.insert(requireData, {isRes=true,id=itemIdCount[1],count=itemIdCount[2]})
		    	end
    		end
    	end

    	Dprint('DragonAdvancedStageView:update unlock_items', requireConfig.unlock_items)		-- 200000;1|200001;1
    	local requireItems = string.split(requireConfig.unlock_items, '|')
    	if requireItems then
    		for i,v in ipairs(requireItems) do
	    		local itemIdCount = string.split(v, ';')
	    		if itemIdCount and #itemIdCount>=2 then
		    		table.insert(requireData, {isRes=false,id=itemIdCount[1],count=itemIdCount[2]})
		    	end
    		end
    	end
	    
	    dump(requireData, 'DragonAdvancedStageView:update data')
	    self.ui:setTableViewDataSource('m_listTableView', requireData)
    end

    return true
end

function DragonAdvancedStageView:onUpButtonClick(  )
	Dprint('DragonAdvancedStageView:onUpButtonClick')
	local function callBack(tbl)
		-- dump(tbl, 'DragonAdvancedStageView:onUpButtonClick callBack')
		if tbl then
			local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
	        if dragonInfo then
	        	local newgrade = tonumber(tbl.grade) or dragonInfo:call('getGrade')
	        	Dprint('DragonAdvancedStageView:onUpButtonClick newgrade',tonumber(tbl.grade),self.dragonUuid)
	        	dragonInfo:call('setGrade', newgrade)
	        end
			CCSafeNotificationCenter:call("postNotification", "DragonCave_New.upgradeGrade")
			PopupViewController:call('removePopupView', self)
		end
	end

	DragonManager.dragonAdvancedStage(self.dragonUuid, callBack)

	-- local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
 --    if dragonInfo then
 --    	local newgrade = tonumber(tbl.grade) or dragonInfo:call('getGrade')
 --    	Dprint('DragonAdvancedStageView:onUpButtonClick newgrade',tonumber(tbl.grade),self.dragonUuid)
 --    	dragonInfo:call('setGrade', newgrade)
 --    end
	-- CCSafeNotificationCenter:call("postNotification", "DragonCave_New.upgradeGrade")
	-- PopupViewController:call('removePopupView', self)
end

-- 关闭按钮
function DragonAdvancedStageView:onCloseButtonClick(  )
	Dprint('DragonAdvancedStageView:onCloseButtonClick')
	PopupViewController:call("removePopupView", self)
end

function DragonAdvancedStageView:onDisableButton(  )
	Dprint('DragonAdvancedStageView:onDisableButton')
	self.ui.m_upButton:setEnabled(false)
end

function DragonAdvancedStageView:onEnter(  )
	Dprint("DragonAdvancedStageView:onEnter")
	registerScriptObserver(self, self.onCloseButtonClick, "DragonAdvancedStageViewClose")
end

function DragonAdvancedStageView:onExit()
	unregisterScriptObserver(self, "DragonAdvancedStageViewClose")
	unregisterScriptObserver(self, "DragonAdvancedStageViewDisableButton")
end

function DragonAdvancedStageView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function DragonAdvancedStageView:onTouchMoved(x, y)
end

function DragonAdvancedStageView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end


return DragonAdvancedStageView