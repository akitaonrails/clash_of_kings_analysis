local TreasureFamMonsterView = class("TreasureFamMonsterView", 
    function()
        return PopupBaseView:create()            
    end
)

function TreasureFamMonsterView:create(levelId)
    local view = TreasureFamMonsterView.new()
    Drequire("game.TreasureFam.TreasureFamMonsterView_ui"):create(view, 0)
	if view:initView(levelId) == false then
		return nil
	end
  	return view
end

function TreasureFamMonsterView:initView( levelId )
	self.m_levelId = levelId
	CCLoadSprite:call("loadDynamicResourceByName", "TreasureFamBg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TreasureFamMonster_face")
	local spr = CCLoadSprite:call("createSprite", "BG_fam_door_1.png")
	self.ui.m_bgNode:addChild(spr)
	local bgName = CCCommonUtilsForLua:getPropByIdGroup("fam_diggings", self.m_levelId, "backdrop") 
	if bgName ~= "" then 
		local spr1 = CCLoadSprite:call("createSprite", bgName .. ".png")
		spr1:setAnchorPoint(cc.p(0.5, 0))
		spr1:setPositionY(-481)
		self.ui.m_bgNode:addChild(spr1)
	end
	local monsterName = CCCommonUtilsForLua:getPropByIdGroup("fam_diggings", self.m_levelId, "monster_pic") 
	if monsterName ~= "" then 
		local spr2 = CCLoadSprite:call("createSprite", monsterName .. ".png")
		spr2:setPositionY(-120)
		self.ui.m_bgNode:addChild(spr2)
	end
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	
	self:refreshView()

	if CCCommonUtilsForLua:isFunOpenByKey("New_Precious_Scene") then 
		self.ui.m_detailNode:setVisible(true)
		self.ui.m_detailBtn:setEnabled(true)
	else
		self.ui.m_detailNode:setVisible(false)
		self.ui.m_detailBtn:setEnabled(false)
	end
end

function TreasureFamMonsterView:refreshView(  )
	self:setTitleName(getLang("4512011")) 
end

function TreasureFamMonsterView:getCallback( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamMonsterView:getCallback")

	if tonumber(tbl.result) ~= 0 then
		PopupViewController:call("removeAllPopupView")
		local view = Drequire("game.TreasureFam.TreasureFamMainView"):create()
		PopupViewController:addPopupInView(view)
		local view = Drequire("game.TreasureFam.TreasureFamPortalView"):create(tbl.attackLevel)
		PopupViewController:addPopupInView(view)
		self:call("closeSelf")
	else
		self.ui.m_attackButton:setEnabled(true)
	end
	local view = Drequire("game.TreasureFam.TreasureFamMonsterResultView"):create(tbl)
	PopupViewController:addPopupView(view)
end

function TreasureFamMonsterView:setAnimation(  )
	-- local aniName = "dj"
	-- if self.animationObj1 then 
	-- 	self.animationObj1:setAnimation(0, tostring(aniName), false)
	-- end
end

function TreasureFamMonsterView:onEnter(  )
	self:refreshView()
	self:onMailListChange()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:setAnimation(dt) end, 1.05, false)
	registerScriptObserver(self, self.getCallback, "treasure_fam_monster_callback")
	registerScriptObserver(self, self.onMailListChange, "mailListChange")
end

function TreasureFamMonsterView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "treasure_fam_monster_callback")
	unregisterScriptObserver(self, "mailListChange")
end

function TreasureFamMonsterView:onMailListChange()
	local mailUnreadCount = MailController:call("getInstance"):call("getMailUnreadCountByChannelType", 16)
	if mailUnreadCount > 0 then
		if not self.m_mailUnreadNode then
			self.m_mailUnreadNode = cc.Node:create()
			self.m_mailUnreadNode:setPosition(cc.p(30, 30))
			if self.ui.m_battleReportButton and self.ui.m_battleReportButton:getParent() then
				self.ui.m_battleReportButton:getParent():addChild(self.m_mailUnreadNode)

				local unreadBGSpr = CCLoadSprite:call("createSprite", "info_green.png")
				self.m_mailUnreadNode:addChild(unreadBGSpr)

				self.m_unreadLabel = cc.Label:create()
				self.m_unreadLabel:setSystemFontSize(22)
				self.m_mailUnreadNode:addChild(self.m_unreadLabel)
			else
				self.m_mailUnreadNode = nil
			end
		end
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(true)
		end
		if self.m_unreadLabel then
			local mailUnreadStr = tostring(mailUnreadCount)
			if mailUnreadCount > 99 then
				mailUnreadStr = "99+"
			end
			self.m_unreadLabel:setString(mailUnreadStr)
		end
	else
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(false)
		end
	end
end

function TreasureFamMonsterView:onAttackButton(  )
	-- local cmd = TreasureFamMonsterTestCmd:create() -- 测试战斗命令
	-- cmd:send()
	self.ui.m_attackButton:setEnabled(false)

	if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_treasure_fam_lua") then
        local view = Drequire("game.CommonPopup.BattleView"):createViewForTreasureFam(TreasureFamType.TreasureFamMonster, 0, "", 0) -- TreasureFamMonster = -101, // 秘境守卫
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    else
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("OpenBattleMarchViewForTreasureMonster"), "name")
		LuaController:call("openPopViewInLua", dict)
	end
end

function TreasureFamMonsterView:onShopButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamShopView"):create()
	PopupViewController:addPopupInView(view)
end

function TreasureFamMonsterView:onBattleReportButtonClick(  )
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	dict:setObject(CCString:create(17), "type")
    LuaController:call("openPopViewInLua", dict)
end

function TreasureFamMonsterView:onGainButtonClick(  )
	local text = getLang("E100008") 
	YesNoDialog:show(text)
end

function TreasureFamMonsterView:onSettingButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamSettingView"):create(false)
	PopupViewController:addPopupView(view)
end

function TreasureFamMonsterView:onDetailButtonClick()
	local view = Drequire("game.TreasureFam.TreasureFamMonsterDetailView"):create(self.m_levelId)
	PopupViewController:addPopupView(view)
end

function TreasureFamMonsterView:onTouchBegan( x,y )
	return true
end
function TreasureFamMonsterView:onTouchMoved( x,y )
	
end

function TreasureFamMonsterView:onTouchEnded( x,y )
	--if isTouchInside(self.ui.m_monsterTouchNode, x ,y) then
	--	local view = Drequire("game.TreasureFam.TreasureFamMonsterTipsView"):create()
	--	PopupViewController:addPopupView(view)
	--end
end

return TreasureFamMonsterView