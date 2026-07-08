
local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

local superClass =  require("game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideBaseIcon")
--主线按钮

--ThemeGuideMainIcon4------------------------------
local ThemeGuideMainIcon4 = class("ThemeGuideMainIcon4",superClass)

function ThemeGuideMainIcon4:ctor()
	self.super:ctor()
end 

function ThemeGuideMainIcon4:create(subConfig,pNode)
	local view = ThemeGuideMainIcon4.new()
	local ccbiName = "ThemeGuideMainIcon"..subConfig.type
	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{})
	if view:initNode(subConfig,pNode) then return view end
end

function ThemeGuideMainIcon4:initNode(subConfig,pNode)
	self.subConfig = subConfig
	self.pNode = pNode
	self:registerTouch()

	self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", subConfig.activity_icon..".png"))
	if self.ui.m_iconName then
		self.ui.m_iconName:setString(getLang(subConfig.activity_name))
	end

	self:refreshIcon(subConfig)
	

	
	self.ui.spineFogs:setVisible(false)
	self:initFogsSpine()
	self:requestEvent()
	return true
end

function ThemeGuideMainIcon4:refreshIcon(subConfig)
 --状态
 local state,time = ThemeGuideCtl:getConfigState(subConfig)
 
 if time ~= nil  and getTimeStamp() < time then
	 utils.attachCDForLabel( self.ui.m_lbTime, tonumber(time),{{func = function ()
		   self:refreshIcon(subConfig)
	 end}})
 end



 
	 self.ui.m_timeNode:setVisible(time ~= nil)
	 self.ui.m_iconLock:setVisible(state == 0)
	 self.ui.m_duihao:setVisible(false)
	 self.ui.m_sprIcon:setUseTouchScale(state < 2)
	 self.ui.m_sprIcon:setScale(0.7)

	 if state == 0 then --按钮变灰色
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, true)
		 self.ui.m_lbTime:setColor(cc.c3b(251,255,155))
	 elseif  state == 1  then 
 
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, false)
		 self.ui.m_lbTime:setColor(cc.c3b(48,28,28))
	 else 
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, true)
		 self.ui.m_lbTime:setColor(cc.c3b(251,255,155))
	 end
	 self.ui.timeBg1:setVisible(state == 1)
	 self.ui.timeBg:setVisible(state == 0 or state == 2)

 
end

function ThemeGuideMainIcon4:refreshRedP()

	local subConfig = self.subConfig
	local isVisible = false
	local state,time = ThemeGuideCtl:getConfigState(subConfig)

	if subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
		local control = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController"):getInstance()
		isVisible = control:isVisibleRed()
	elseif subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_142 then 
		local control = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl"):getInstance()
		isVisible = control:isVisibleRed()

	end
	

	 -- body
	 self.ui.m_redPoint:setVisible(isVisible) 

 
end

function ThemeGuideMainIcon4:nodeFadeOut()
	-- body
	self.ui.m_nodeRoot:setScale(0)
	--self.ui.m_nodeRoot:setOpacity(0)
	local func =  cc.CallFunc:create(function ()
		--self.ui.m_nodeRoot:setVisible(true)
		self.fogsAction = false
		self:refreshIcon(self.subConfig)

		if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
			--ThemeGuidePowerView
			gNotifierCenter:trigger("ThemeGuidePowerView")
		end 
	end)
	local scaleto = cc.ScaleTo:create(1,1)
	self.ui.m_nodeRoot:runAction(cc.Sequence:create(scaleto,func))
end

function ThemeGuideMainIcon4:updateFogsSpine(state)
 -- body

        local isVisible =  (state ==1 or state == -1)
		if not self.fogsSpine then
			-- body
			self.ui.m_nodeRoot:setVisible(true) --米有迷雾直接显示

			return
		end
		


		self.ui.spineFogs:setVisible(isVisible)
		self.ui.m_nodeRoot:setVisible(not isVisible)

		
		self.fogsSpineState = state
		if self.fogsSpine then
			-- body
			if state == 1 then
				self.fogsSpine:setAnimation(0, "unlcok", true)
				self:runTipAction()
			end
		end
		self:refreshIcon(self.subConfig)
        
		if not  isVisible then
			-- body
			self:UpdateZOrder()

			if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
				gNotifierCenter:trigger("ThemeGuidePowerView")
			end 
		end
		
end


function ThemeGuideMainIcon4:touchIcon()
 --状态
 local subConfig = self.subConfig
 local state,time = ThemeGuideCtl:getConfigState(subConfig)

 if state == 0 then
	 --弹出倒计时
	 ThemeGuideCtl:showCountDown({endTime = time,name = subConfig.activity_name,desc = subConfig.activity_desc})
 elseif state == 1 then
	 --进行中
	 --   当前版本小于目标版本
	 if   subConfig.version and subConfig.version~= ""   and  (not ThemeGuideCtl:isAppVersionBigThan(subConfig.version))  then
		 
		 CCCommonUtilsForLua:call("flyHint", "", "", getLang("145035"))
		 return 
	  end 
	  

		 ThemeGuideCtl:JumpChangeView(subConfig.id,true)

		 self:refreshRedP(subConfig.type)

 elseif state == 2 then

		 ThemeGuideCtl:JumpChangeViewEnd(subConfig.id)
		 -- body
 end
end


function ThemeGuideMainIcon4:fogsUnlock(fogsId) 
 -- body
	 
	if self.fogsAction and self.fogsAction == true then
		-- body
		return 
	end
	 if self.subConfig.id == fogsId then
	 -- body
		 local function playEnd()
			 self.ui.spineFogs:setVisible(false)
			 self.ui.m_nodeRoot:setVisible(true)
			 self.fogsSpineState =  2
			 

			self:nodeFadeOut()
			
             self:refreshRedP() 
			 self:UpdateZOrder()
			 
		 end
		 --延时弹出倒计时
		 self.fogsAction = true
		 self.fogsSpine:setAnimation(0, "fadeout", false)

		 self.ui.m_nodeTip:stopAllActions()
		 self.ui.m_nodeTip:setVisible(false)
		 runTimeDelayFunc(self, playEnd, 1.5)
	end 
end


function ThemeGuideMainIcon4:onEnter()
 	self:refreshRedP()
end


function ThemeGuideMainIcon4:updateRed(Id)

 if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
	 local control = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController"):getInstance()
	 isVisible = control:isVisibleRed()
	 self.ui.m_redPoint:setVisible(isVisible)
 elseif self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_142 then
	local control = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl"):getInstance()
	isVisible = control:isVisibleRed()
 end

end

function ThemeGuideMainIcon4:closeSchedule1()
	-- bod

	if self.v_scheduleId1 then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId1)
		self.v_scheduleId1 = nil
	end
end

function ThemeGuideMainIcon4:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end

end

function ThemeGuideMainIcon4:requestEvent()

	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
	gNotifierCenter:listen("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 

	if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140  then
		gNotifierCenter:listen("MSG_UPDATE_RED", self.updateRed, self) --收集
	elseif self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_142  then
		gNotifierCenter:listen("MSG_UPDATE_RED", self.updateRed, self) --收集 
	end 

end
function ThemeGuideMainIcon4:onCleanup()
 -- body
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
	gNotifierCenter:ignore("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
		gNotifierCenter:ignore("MSG_UPDATE_RED", self.updateRed, self) --收集
	elseif self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_142 then
		gNotifierCenter:ignore("MSG_UPDATE_RED", self.updateRed, self) --收集
	end 

	if self.ui.m_nodeTip then
		self.ui.m_nodeTip:stopAllActions()

	end

	self:closeSchedule()
	self:closeSchedule1()
end

function ThemeGuideMainIcon4:onExit()

end

return ThemeGuideMainIcon4
