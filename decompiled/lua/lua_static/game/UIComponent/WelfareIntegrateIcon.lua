local WelfareIntegrateIcon = class("WelfareIntegrateIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

MSG_UPDATE_TIP_COUNT = "integrate_cell_refresh_tip_count"
MSG_UPDATE_TIP_COUNT_MAIN = "integrate_cell_refresh_tip_count_in_main_view"
function WelfareIntegrateIcon.create(nodeSize, contentSize)
	if CCCommonUtilsForLua:isFunOpenByKey("entrance_integration") == false or GlobalData:call("shared"):getProperty("isDragonWarmUp") then
		return false
	end
	
	local view = WelfareIntegrateIcon.new(nodeSize)
	if view:initView(nodeSize, contentSize) then
		return view
	end

	return false
end

function WelfareIntegrateIcon:initView(nodeSize, contentSize)
	self:registerEvents()
	self:setContentSize(nodeSize)
	
	local offsetY = -13;
	local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5+offsetY))
	end

	local spr = CCLoadSprite:createSprite("7dayIcon.png")
	if spr then
		self:addChild(spr)
		spr:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5 + offsetY))
		spr:setScale(0.70)
	end

	local tip = cc.Node:create()
	local red = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
	local cntLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
	red:setScale(1.3)
	tip:addChild(red)
	tip:addChild(cntLabel)
	cntLabel:setPositionY(3)
	tip:setVisible(false)
	tip:setPosition(cc.p(nodeSize.width*0.8, nodeSize.width*0.8 + offsetY))
	self:addChild(tip)
	self.m_redTip = tip
	self.cntLabel = cntLabel
	self:updateRedTip()

	self:setVisible(true)
	local function delayUpdateRedTip(dt) 
		-- dump("delayUpdateRedTip(dt)+++")
		self:showGuideHand(true)
		self:updateRedTip()
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(delayUpdateRedTip, 5, false)

	if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE or FunOpenController:isOpen(FUN_ICON_UI_Welfare) == false then
        self:setVisible(false)
    end

	return true
end

function WelfareIntegrateIcon:addGuidHand(bAdd)
	dump(bAdd,"WelfareIntegrateIcon:addGuidHand+++")
	if bAdd then 
		if not self.m_flyArrow then 
			self.m_flyArrow = CCLoadSprite:call("createSprite", "UI_hand.png")
		    -- self.m_flyArrow:setAnchorPoint(ccp(0, 0))
		    self.m_flyArrow:setRotation(160)
		    self.m_flyArrow:setPosition(ccp(-30, -50))
			self.m_flyArrow:setVisible(true)
			self:addChild(self.m_flyArrow)

			local moveBy = cc.MoveBy:create(0.5, ccp(20, 30))
			local moveRBy = cc.MoveBy:create(0.5, ccp(-20, -30))
			local fadeAction = cc.Sequence:create(moveBy, moveRBy)
			local fadeForever = cc.RepeatForever:create(fadeAction)
			self.m_flyArrow:runAction(fadeForever)

			local node = cc.Node:create()
			self:addChild(node)
			performWithDelay(node, function() self:hideFlyArrow() end, 99999.0)
		end
	else
		self:hideFlyArrow()
	end
end

function WelfareIntegrateIcon:hideFlyArrow()
	if self.m_flyArrow then 
		self.m_flyArrow:stopAllActions()
		self.m_flyArrow:removeFromParent()
		self.m_flyArrow = nil
	end
end

function WelfareIntegrateIcon:showGuideHand( bShow )
	self.curGuideCtrl = nil
	if not bShow then
		self:addGuidHand(false)
		return
	end
	local allCtrler = self:getAvailableCtrlTbl()
	for k,v in pairs(allCtrler) do 
		if v.ctrl and v.ctrl.isNeedGuideHand then
			self.curGuideCtrl = v.ctrl
			self:addGuidHand(true)
			break
		end
	end
end

function WelfareIntegrateIcon:onExit( )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_TIP_COUNT_MAIN)
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_REQUEST_TIP_COUNT")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end

end

function WelfareIntegrateIcon:registerEvents()
	-- dump("WelfareIntegrateIcon:registerEvents+++")
	local function updateRedTipCnt(ref)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_TIP_COUNT_MAIN)

	local function requestRedTipCnt(ref)
		--新BP王者之征需要在关闭常规活动面板时请求红点数据
		local bp2026Ctrl = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()
		if bp2026Ctrl and bp2026Ctrl:checkOpen() then
			bp2026Ctrl:reqUIData()
		end
	end
	local handler1 = self:registerHandler(requestRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_REQUEST_TIP_COUNT")
end

function WelfareIntegrateIcon:getAvailableCtrlTbl()
	local allCtrler = require("game.WelfareIntegrate.WelfareIntegrateMainController").getAvailableCtrlTbl(1)
	return allCtrler
end

function WelfareIntegrateIcon:updateRedTip()
	--【Awen】整合任务
	if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and (not GlobalDataCtr.checkIsGreenServer()) then
		self:setVisible(false)
		return
	end
	-- dump("WelfareIntegrateIcon:updateRedTip")
	if self.m_redTip == nil then 
		return 
	end
	local totalCnt = 0
	local displayNum = 0
	local allCtrler = self:getAvailableCtrlTbl()
	local show_str = nil
	for k,v in pairs(allCtrler) do 
		-- dump("ctrl name:"..v.key.." ,tip count:"..v.ctrl:getTipsCount())
		if v.ctrl then 
			local cnt = v.ctrl.getTipsCount and v.ctrl:getTipsCount() or 0
			if cnt then
				if type(cnt) == 'string' and not show_str then
					show_str = cnt
				elseif cnt > 0 then 
					totalCnt = totalCnt + cnt
					local dotOnly = v.ctrl.isIntegrateTipsDotOnly and v.ctrl:isIntegrateTipsDotOnly()
					if not dotOnly then
						displayNum = displayNum + cnt
					end
				end
			end
		end
	end

	if totalCnt > 0 then
		if self.m_notiPic then
			self.m_notiPic:setVisible(false)
		end
		self.cntLabel:setString(displayNum > 0 and tostring(displayNum) or "")
		self.m_redTip:setVisible(totalCnt > 0)
	else
		if show_str then
			local isPic = string.find(show_str,'.png')
			if isPic then
				local pic_arr = string.split(show_str,'|')

				local pic_name = pic_arr[1]
				local act_name = pic_arr[2]
				if self.m_notiPic then
					self.m_notiPic:setVisible(true)
					self.m_notiPic:setSpriteFrame(utils.getSafeSpriteFrame(pic_name,"new_func_Icon.png"))
				else
					local spr = utils.getSafeSprite(pic_name,"new_func_Icon.png")
					local px,py = self.m_redTip:getPosition()
					local pa = self.m_redTip:getParent()
					spr:setPosition(cc.p(px - 10,py))
					pa:addChild(spr)
					spr.m_oriPos = cc.p(px - 10,py)

					self.m_notiPic = spr
				end

				if act_name and self.m_notiPic then
					if act_name == 'up_down' then
						local oriPos = self.m_notiPic.m_oriPos
						self.m_notiPic:setPosition(oriPos)
						self.m_notiPic:stopAllActions()
						self.m_notiPic:runAction(utils.getUpDownAction(oriPos.x,oriPos.y+5,oriPos.y))
					end
				end
			else
				if self.m_notiPic then
					self.m_notiPic:setVisible(false)
				end
				self.cntLabel:setString(show_str)
				self.m_redTip:setVisible(true)
			end
		else
			if self.m_notiPic then
				self.m_notiPic:setVisible(false)
			end
			self.cntLabel:setString("")
			self.m_redTip:setVisible(false)
		end
	end
end

function WelfareIntegrateIcon:touchEvent()
	--【Awen】整合任务
	if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and (not GlobalDataCtr.checkIsGreenServer()) then
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local params = nil
	if self.curGuideCtrl then 
		self.curGuideCtrl:setGuideOver("Main")
		params = {firstViewKey=self.curGuideCtrl:getViewKey()}
		self:showGuideHand(false)
	end
	if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and GlobalDataCtr.checkIsGreenServer() then
		if not params then
			params = {}
		end
		params.title = getLang("52666229")
		params.fromType = 1--1右上日常入口
	end
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

function WelfareIntegrateIcon:onSceneChanged(sceneId)
	Dprint('UiCompoentLuaLayer WelfareIntegrateIcon:onSceneChanged')
	--【Awen】整合任务
	if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and (not GlobalDataCtr.checkIsGreenServer()) then
		self:setVisible(false)
	else		
		if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE or FunOpenController:isOpen(FUN_ICON_UI_Welfare) == false then
			self:setVisible(false)
		else
			if GlobalDataCtr.checkIsGreenServer() then
				local allCtrler = self:getAvailableCtrlTbl()
				self:setVisible(#allCtrler > 0)
			else
				self:setVisible(true)
			end
		end
	end
end

return WelfareIntegrateIcon
