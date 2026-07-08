--[[
	龙进阶兑换面板
	2018.5.15	Awen
--]]

local DragonAdvancedStageExchangeView = class("DragonAdvancedStageExchangeView", function()
    return PopupBaseView:create()
end)
DragonAdvancedStageExchangeView.__index = DragonAdvancedStageExchangeView

------------------------------------------ DragonAdvancedStageExchangeView Start --------------------------------------------
function DragonAdvancedStageExchangeView.create( dragonUuid )
	local view = DragonAdvancedStageExchangeView.new()
	Drequire("game.NewDragon.DragonAdvancedStageExchangeView_ui"):create(view, 0)
	if view:initView( dragonUuid ) == false then
		return nil
	end
  	return view
end

function DragonAdvancedStageExchangeView:initView( dragonUuid )
	Dprint("DragonAdvancedStageExchangeView: dragonUuid="..dragonUuid)
	self.dragonUuid = dragonUuid
	-- 标题
    self.ui.m_titleLabel:setString(getLang('4200018'))	--4200018=天赋点数兑换

	-- 4200019=上古巨龙，毁天灭地。所过之处，万物飞灰。\n\n巨龙血脉已经苏醒，投入天赋点数，激活至强战力，助您摧毁敌人！ \n\n要现在就开始兑换吗？
    self.ui.m_desLabel:setString(getLang('4200019'))
    
    -- 按钮
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_goButton, getLang("150332"))	--150332=兑换
end

function DragonAdvancedStageExchangeView:onGoButtonClick(  )
	Dprint("DragonAdvancedStageExchangeView:onGoButtonClick")
	local function callBack(tbl)
		-- dump(tbl, "DragonAdvancedStageExchangeView:onGoButtonClick callBack")
		GameController:call("getInstance"):call("removeWaitInterface")
		if tbl then
			local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
	        if dragonInfo then
	        	local newExchgGrade = tonumber(tbl.exchgGrade) or dragonInfo:call('getExchgGrade')
	        	-- Dprint('DragonAdvancedStageView:onUpButtonClick newgrade',tonumber(tbl.exchgGrade),tbl.point,self.dragonUuid)
	        	dragonInfo:call('setExchgGrade', newExchgGrade)
	        end
			DragonActiveSkillManagerNew.getInstance():setTalentPoints(self.dragonUuid, tonumber(tbl.point) or 0)
			if tbl.getPoint then
				DragonActiveSkillManagerNew.getInstance():setTalentExchgPoints(self.dragonUuid, tonumber(tbl.getPoint) or 0)
			end
			
			CCSafeNotificationCenter:call("postNotification", "DragonTalentView.exchgGrade")
			CCSafeNotificationCenter:call("postNotification", "DragonTalentView.animPlus")
			PopupViewController:call('removePopupView', self)
		else
			self.ui.m_goButton:setEnabled(true)
		end
	end

	self.ui.m_goButton:setEnabled(false)
	GameController:call("getInstance"):call("showWaitInterface")
	DragonManager.exchgNewTalentPoint(self.dragonUuid, callBack)
	
	-- local tanlentInfo = DragonActiveSkillManagerNew.getInstance():getTanlentInfo(self.dragonUuid)
	-- if tanlentInfo then
	-- 	tanlentInfo.tanlentPoints = 101
	-- end
	-- CCSafeNotificationCenter:call("postNotification", "DragonTalentView.exchgGrade")
	-- PopupViewController:call('removePopupView', self)
end


return DragonAdvancedStageExchangeView