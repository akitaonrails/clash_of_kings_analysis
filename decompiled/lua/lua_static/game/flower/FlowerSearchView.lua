local FlowerSearchView = class("FlowerSearchView",PopupBaseView)
local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16
function FlowerSearchView:create()
    local view = FlowerSearchView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FlowerSearchView.ccbi",0,nil,true,
        {"onOkBtnClick"})
    if view:initView() then
        return view
    end
end
function FlowerSearchView:initView()
	local msg = {"52512601","52512602"}
	local title = {getLang("112127").."ID",getLang("112132")}
	for i=1,2 do
		local editSize = self.ui["m_editNode"..i]:getContentSize()
		local editpic = CCLoadSprite:call("createScale9Sprite", "01_24.png")
		local editBox = CCEditBox:create(editSize, editpic)
		self["m_editBox"..i] = editBox
		editBox:setMaxLength(MAX_NAME_CHAR)
		editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
		editBox:setFontColor(cc.c3b(0, 0, 0))
		editBox:setAnchorPoint(cc.p(0, 0))
		editBox:setPosition(ccp(0, 0))
		editBox:setPlaceHolder(getLang(msg[i]))
		self.ui["m_editNode"..i]:addChild(editBox)
		self.ui["m_lb"..i]:setString(title[i])
	end
	--52512600=输入需要送礼物的领主信息
	self.ui.m_msgLabel:setString(getLang("52512600"))
	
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
    return true
	
end


function FlowerSearchView:onOkBtnClick()
	local nickName = self.m_editBox2:getText()
	local serverId = self.m_editBox1:getText()
	if (string.len(nickName) < MIN_NAME_CHAR) then
		--105223=此名称太短，至少需要3个字符，请修改
		CCCommonUtilsForLua:call("flyText", getLang("105223"))
		return
	end
	local serverId = tonumber(serverId)
	if not serverId then
		LuaController:flyHint("","",getLang("112127").."ID"..getLang("176259")) 
		return
	end

	self:requestData(nickName,serverId)
	
end

function FlowerSearchView:requestData(nickName,serverId)    
    require("game.flower.FlowerController").getInstance():search(nickName,serverId)
end

function FlowerSearchView:getDataBack( ref )
	local dict = dictToLuaTable(ref)
	if dict and dict.array then
		local dataTbl = {}
		dataTbl.data = dict.array

		if #dataTbl.data == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440163"))--9440163=未搜索到名字相应的领主
			return
		end

        PopupViewController:call("removePopupView", self)
        
		local view = Drequire("game.flower.FlowerSearchList"):create(dataTbl)
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440163"))--9440163=未搜索到名字相应的领主
	end
end

function FlowerSearchView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_bg, x, y) then
		return true
	end
end

function FlowerSearchView:onTouchEnded(x, y)
	PopupViewController:call("removePopupView", self)
end
function FlowerSearchView:onEnter()
    registerScriptObserver(self, self.getDataBack, "Player_Search_Result")
end


function FlowerSearchView:onExit()
    unregisterScriptObserver(self, "Player_Search_Result")
end
return FlowerSearchView