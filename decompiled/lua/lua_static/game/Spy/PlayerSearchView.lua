--[[ 
	搜索领主界面
 ]]
local PlayerSearchView = class("PlayerSearchView", function() return PopupBaseView:call("create") end)
PlayerSearchView.__index = PlayerSearchView

local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

function PlayerSearchView:create(item, heroid, skillid)
	return PlayerSearchView.new(item, heroid, skillid)
end

function PlayerSearchView:ctor(item, heroid, skillid)
	Drequire("game.Spy.PlayerSearchView_ui"):create(self, 1)
	
	self.m_item = item
	self.m_heroid = heroid
	self.m_skillid = skillid

	self:initView()
end

function PlayerSearchView:initView()
	local editSize = self.ui.m_nameNode:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "01_24.png")
	self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setMaxLength(MAX_NAME_CHAR)
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
	self.m_editBox:setAnchorPoint(cc.p(0, 0))
	self.m_editBox:setPosition(ccp(0, 0))
	--105214=在此输入昵称
    self.m_editBox:setPlaceHolder(getLang("105214"))
    self.ui.m_nameNode:addChild(self.m_editBox)

	--9440151=领主名称
	self.ui.m_nameLabel:setString(getLang("9440151"))
	--9440152=输入需要查找领主的名称
	self.ui.m_msgLabel:setString(getLang("9440152"))
	
	--113232=查找
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("113232"))

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:initText()
end

function PlayerSearchView:initText()

end

function PlayerSearchView:onOkBtnClick()
	local nickName = self.m_editBox:getText()
	if (string.len(nickName) < MIN_NAME_CHAR) then
		--105223=此名称太短，至少需要3个字符，请修改
		CCCommonUtilsForLua:call("flyText", getLang("105223"))
	else
		self:requestData(nickName)
	end
end

function PlayerSearchView:requestData(nickName)
	local cmd = Drequire("game.command.PlayerSearchCmd").create("search.player.spy", tostring(nickName), tostring(self.m_item), self.m_heroid, self.m_skillid)
	cmd:sendAndRelease()
end

function PlayerSearchView:getDataBack( ref )
	local dict = dictToLuaTable(ref)
	if dict and dict.userDataList then
	--dump("PlayerSearchView:getDataBack dict", dict)
		-- local dataTbl = CCDictionary:create() 
		-- dataTbl:setObject(CCString:create(self.m_item), "item")
		-- dataTbl:setObject(dict.userDataList, "data")
		local dataTbl = {}
		dataTbl.item = self.m_item
		dataTbl.data = dict.userDataList
		if dict.spyType then
			dataTbl.spyType = dict.spyType
			dataTbl.generalId = self.m_heroid
			dataTbl.skillId = self.m_skillid
		end
		dump(dataTbl , "PlayerSearchView getDataBack dataTbl")
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.Spy.PlayerSearchListView"):create(dataTbl, true)
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440163"))--9440163=未搜索到名字相应的领主
	end
end


function PlayerSearchView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_bg, x, y) then
		return true
	end
end

function PlayerSearchView:onTouchEnded(x, y)
	PopupViewController:call("removePopupView", self)
end

function PlayerSearchView:onEnter()
    registerScriptObserver(self, self.getDataBack, "Player_Search_Result")
end


function PlayerSearchView:onExit()
    unregisterScriptObserver(self, "Player_Search_Result")
end
return PlayerSearchView
