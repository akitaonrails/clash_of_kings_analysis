local CiviMiracleFindCityView = class("CiviMiracleFindCityView",
	function()
		return PopupBaseView:create()
	end
)

function CiviMiracleFindCityView:create(skillId)
	local view = CiviMiracleFindCityView.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFindCityView_ui"):create(view, 1)
	if view:initView(skillId) then
		return view
	end
end

function CiviMiracleFindCityView:initView(skillId)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)
		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.ui.nodeccb:setScale(2.0)
		end

		self.skillId = skillId
		self:call("setModelLayerOpacity", 0)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("250058"))
		self.cmdHelper = require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper")

		local skillName = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_skill", tostring(skillId), "name")
        self.ui.m_lblTitle:setString(getLang(skillName))
        self.ui.m_lblTitle1:setString(getLang("146403"))

		self.ui.m_nodeCity:setVisible(false)
		self.m_xEdit = self:createEditBox(self.ui.m_xNode, "01_24.png", 4)
		self.m_yEdit = self:createEditBox(self.ui.m_yNode, "01_24.png", 4)

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		return true
	end

	return false
end

function CiviMiracleFindCityView:createEditBox(baseNode, pic, maxLength)
    local editSize = baseNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", pic)
    local editBox = CCEditBox:create(editSize,editpic)
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setFontColor(cc.c3b(96, 93, 91))
    editBox:setPlaceholderFontColor(cc.c3b(96, 93, 91))
    editBox:setText("0")
    editBox:setMaxLength(maxLength)
    editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    baseNode:addChild(editBox)

    local function editCB (strEventName,pSender)
        dump("editCB pSender is: " ..tostring(pSender))
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(editBox)

        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    return editBox
end

function CiviMiracleFindCityView:refreshView(param)
	if param then
		local data = dictToLuaTable(param)
		if data.uid then
			self.ui.m_nodeCity:setVisible(true)
			self.ui.m_hintText:setVisible(false)

			self.targetUid = data.uid
		 	self.ui.m_lblCityName:setString(data.name)

		    local picPath = data.pic
		    if "" == picPath then
		        picPath = "g044.png"
		    else
		        picPath = picPath .. ".png"
		    end

		    local icon = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		    CCCommonUtilsForLua:setSpriteMaxSize(icon, 104, true)
		    self.ui.m_nodeCityPic:addChild(icon)

		    local picVer = atoi(data.picVer)
		    if (CCCommonUtilsForLua:call('isUseCustomPic', picVer)) then
		        self.m_headImgNode = HFHeadImgNode:call('create')

		        local uid = data.uid
		        local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
		        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_nodeCityPic, picUrl, 1.0, 104, true)
		    end

            local location = WorldController:call("getPointByIndex", atoi(data.pointId))
            self.ui.m_lblCityLv:setString(tostring(location.x) .. "," .. tostring(location.y))
		else
			self.ui.m_nodeCity:setVisible(false)
			self.ui.m_hintText:setVisible(true)
			self.ui.m_hintText:setString(getLang("146363"))
		end
	end
end

function CiviMiracleFindCityView:onEnter( ... )
	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.findPlayer")

	local function callback2() self:call("closeSelf") end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "civiMiracle.findPlayerClose")
end

function CiviMiracleFindCityView:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.findPlayer")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.findPlayerClose") 
end

function CiviMiracleFindCityView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_touchTimeS = GlobalData:call("getTimeStamp")
		self.m_touchPoint = ccp(x, y)
		return true
	end

	return false
end

function CiviMiracleFindCityView:onTouchMoved(x, y)
	-- body
end

function CiviMiracleFindCityView:onTouchEnded(x, y)
	local now = GlobalData:call("getTimeStamp")
	if now - self.m_touchTimeS > 0 then return end
	if ccpDistance(ccp(x, y), self.m_touchPoint) > 10 then return end
	
	self:call("closeSelf")
end

function CiviMiracleFindCityView:onSearchClick( ... )
	local posX = tonumber(self.m_xEdit:getText())
	local posY = tonumber(self.m_yEdit:getText())
	Dprint("posX:", posX, " posY:", posY)
	if nil == posX or nil == posY then
	    return 
	end

	local searchVal = ""
	local searchType = "pointId"
	local cIndex =  WorldController:call("getIndexByPoint", ccp(posX, posY))
	Dprint("cIndex", cIndex)
	if cIndex > 0 then
	    searchVal = tostring(cIndex)
	end
	self.cmdHelper.searchPlayer(searchType, searchVal)

end

function CiviMiracleFindCityView:onUseClick()
	if self.targetUid then
		GameController:call("showWaitInterface1", self.ui.m_useBtn)
		self.cmdHelper.useAllianceCiviSkill(self.skillId, self.targetUid)
	end
end

return CiviMiracleFindCityView