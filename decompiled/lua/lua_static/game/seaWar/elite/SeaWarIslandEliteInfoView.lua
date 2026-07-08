
-- -- 新海域 海岛精英玩家操作界面
local SeaWarIslandEliteInfoView = class("SeaWarIslandEliteInfoView",
	function()
		return PopupBaseView:create()
	end
)

function SeaWarIslandEliteInfoView:create(params)
	local view = SeaWarIslandEliteInfoView.new()
	Drequire("game.seaWar.elite.SeaWarIslandEliteInfoView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function SeaWarIslandEliteInfoView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self.params = params
	self:setDataConfig()
	self:refreshView()

	return true
end

function SeaWarIslandEliteInfoView:setDataConfig()
	self.funData = {}
	local SWCampAuth = self.swCtrl:getCampAuth()
	local funSetCamp = function (auth, des)
		
		if auth == SWCampAuth.SA_CAMP_APPLY_PASS_ELITE 
		and not self.swCtrl:getIsEliteCanUp() then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000210"))
			return
		end
		local params = {
			toUid = self.params.uid,
			auth = auth,
			type = 2
		}
		local function doSet()
			self:call("closeSelf")
			self.swCtrl:reqSetCamp(params)
		end
	
		YesNoDialog:call("show", getLang(des), cc.CallFunc:create(doSet))
	end

	local funPlayerInfo = function ()
		self:call("closeSelf")
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("RoleInfoView"), "name")
		dict:setObject(CCString:create(self.params.uid), "uid")
		LuaController:call("openPopViewInLua", dict)
	end

	local funExit = function ()
		local function doExit()
			self:call("closeSelf")
			self.swCtrl:reqExitCamp()
		end
	
		YesNoDialog:call("show", getLang("80000205"), cc.CallFunc:create(doExit))
	end

	self.dataConfig = {
		["1"] = {
			{},
			{title="108552", icon="tile_pop_icon2.png", posX=0, fun=funPlayerInfo, canOp=true},
			{title="80000200", icon="alliacne_kickOut.png", posX=120, fun=funSetCamp, auth=SWCampAuth.SA_CAMP_APPLY_NO, des="80000208", canOp=false},
		}, -- 岛主
		["2"] = {
			{title="108552", icon="tile_pop_icon2.png", posX=-60, fun=funPlayerInfo, canOp=true},
			{title="80000209", icon="alliacne_kickOut.png", posX=60, fun=funExit, canOp=false},
		}, -- 自己
		["3"] = {{title="108552", icon="tile_pop_icon2.png", posX=0, fun=funPlayerInfo, canOp=true}}, -- 他人
	}

	if atoi(self.params.auth) == SWCampAuth.SA_CAMP_APPLY_PASS_MAN then
		self.dataConfig["1"][1] = {title="115109", icon="AllianceUpRank.png", posX=-120, fun=funSetCamp, auth=SWCampAuth.SA_CAMP_APPLY_PASS_ELITE, des="80000206", canOp=false}
	elseif atoi(self.params.auth) == SWCampAuth.SA_CAMP_APPLY_PASS_ELITE then
		self.dataConfig["1"][1] = {title="115110", icon="allianceDownRank.png", posX=-120, fun=funSetCamp, auth=SWCampAuth.SA_CAMP_APPLY_PASS_MAN, des="80000207", canOp=false}
	end

	self.index = 3
    if self.params.ownAuth == SWCampAuth.SA_CAMP_APPLY_PASS_MASTER then
        self.index = self.params.uid == utils.getSelfUid() and 3 or 1
    elseif self.params.ownAuth == SWCampAuth.SA_CAMP_APPLY_PASS_ELITE 
    or self.params.ownAuth == SWCampAuth.SA_CAMP_APPLY_PASS_MAN then
        self.index = self.params.uid == utils.getSelfUid() and 2 or 3
    end
end

function SeaWarIslandEliteInfoView:refreshView()
	local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", self.params.u_info.pic)
	local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
	icon:setScale(1.2)
	self.ui.m_nodeHead:removeAllChildren()
	self.ui.m_nodeHead:addChild(icon)
	self.ui.m_titleLabel:setString(string.format("(#%s)%s", self.params.u_info.sid, self.params.u_info.name))

	self.funData = self.dataConfig[tostring(self.index)]
	self.ui.m_nameText1:setString(getLang("108552"))
	for k, v in ipairs(self.funData) do
		if table.isNilOrEmpty(v) then
			self.ui["m_node" .. k]:setVisible(false)
		else
			self.ui["m_node" .. k]:setVisible(true)
			self.ui["m_node" .. k]:setPositionX(v.posX)
			local sf = utils.getSafeSpriteFrame(v.icon,"blankFrame.png")
			self.ui["m_sprFun" .. k]:setSpriteFrame(sf)
			self.ui["m_nameText" .. k]:setString(getLang(v.title))
		end
	end
end

function SeaWarIslandEliteInfoView:onEnter( )
	
end

function SeaWarIslandEliteInfoView:onExit( )
	
end

function SeaWarIslandEliteInfoView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SeaWarIslandEliteInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SeaWarIslandEliteInfoView:onCloseButtonClick()
	self:call("closeSelf")
end

function SeaWarIslandEliteInfoView:onClickBtnFun(pSender, event)
	local tag = pSender:getTag()
	if self.funData[tag] and self.funData[tag].fun then
		if not self.swCtrl:isEliteCanOp() and not self.funData[tag].canOp then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000202"))
			return
		end
		local auth = self.funData[tag].auth
		local des = self.funData[tag].des
		self.funData[tag].fun(auth, des)
	end
end

return SeaWarIslandEliteInfoView