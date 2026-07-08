
local ToNewServerChooseView = class("ToNewServerChooseView", function ()
	return PopupBaseView:create()
	end)

function ToNewServerChooseView.create ()
	local view = ToNewServerChooseView.new()
    Drequire("game.activity.toNewServer.ReturnOfKing_V2.ToNewServerChooseView_V2_ui"):create(view, 1)
    -- Drequire("game.activity.toNewServer.ToNewServerChooseView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
  	return nil
end

--构造
function ToNewServerChooseView:ctor ()	
	self.ctl = ToNewServerController.getInstance()
end

--初始化
function ToNewServerChooseView:initView ()
	-- self:init(true, 0)
	 
	local winsize = cc.Director:getInstance():getIFWinSize()

	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad_2")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityIcon")
	CCLoadSprite:call("loadDynamicResourceByName", "ItemIcon")
  	
	self.ui.m_titleTxt:setString(getLang('176182'))
	self.ui.m_oldServerLabel:setString(getLang("176185"))
	self.ui.m_newServerLabel:setString(getLang("176184"))
	self.ui.m_BtnOldServer:setEnabled(false)
	self.ui.m_BtnNewServer:setEnabled(true)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_ActBtn, getLang('133061')) --开启活动
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_InfoBtn, getLang('108730'))

	self.index = 1
	self:setRewardTblData()

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

	self.ui.m_oldServerTblView:setVisible(true)

	self.ui.m_newServerTblView:setVisible(false)

	local text1 = getLang("4249611")
	
	-- text1 = "<c ffffffff>选择在本王国继续征战，您将免费获取总价值<c ffff00ff>30万金币<c ffffffff>的礼包，以及回归玩家专属奖励"
	local text2 = getLang("4249612")
	local viewSize = self.ui.m_labelNode:getContentSize()
	self.contentLabel1 = IFHyperlinkText:call("create",text1,cc.size(viewSize.width-20,0), false, false)
    self.contentLabel1:setAnchorPoint(cc.p(0,1))
    self.contentLabel1:setPosition(ccp(10,100))
    self.contentLabel2 = IFHyperlinkText:call("create",text2,cc.size(viewSize.width-20,0), false, false)
    self.contentLabel2:setAnchorPoint(cc.p(0,1))
    self.contentLabel2:setPosition(ccp(10,100))
    self.ui.m_labelNode:addChild(self.contentLabel1)
    self.ui.m_labelNode:addChild(self.contentLabel2)

    if self.contentLabel2:getContentSize().height < viewSize.height - 30 then
    	self.contentLabel2:setPositionY(80)
    end

    if self.contentLabel1:getContentSize().height < viewSize.height - 30 then
    	self.contentLabel1:setPositionY(80)
    end

    self.contentLabel2:setVisible(false)
	return true
end

--奖励内容数据整理,reward为空的数据需要来自服务器的浮动数值填充。。。。。
function ToNewServerChooseView:setRewardTblData()

	local XMLData = CCCommonUtilsForLua:getGroupByKey("lucky_return_reward")
	-- dump(XMLData,"hxq XMLData is")


	self.pageOneData = {}--本服奖励数据
	self.pageTwoData = {}--新服奖励数据

	--初次筛选前台数据
	local tempDataOne = {}
	local tempDataTwo = {}

	local oldServerData = self.ctl.oldServerData
	local newServerData = self.ctl.newServerData
	-- dump(oldServerData,"hxq oldServerData is")
	
	--前置加载一下rewardId，保证打开界面的时候看得到奖励
	local function reLoadData( tbl, _type)
		if tbl.reward ~= "" then
			local rewardTbl = string.split(tbl.reward,"|")
			local toolTbl = {}
			for k ,v in pairs(rewardTbl or {}) do
				local rwdId = v or ""
				
				GlobalData:call("checkAndRequestRewardData", rwdId)			       	
			end
		end
	end

	for k, v in pairs(XMLData or {}) do
		if v.type == "1" then
			reLoadData(v,1)
			if v.reward == nil or v.reward == "" then
				v.showType = "serverold"
				if #oldServerData == 0 then
					--请求数据
					-- dump("hxq serverold send")
					myRequire("game.activity.toNewServer.ToNewServerCmd")('old'):send()
				end
			else
				v.showType = "xml"
			end
			self.pageOneData[#self.pageOneData+1] = v
			
		else
			reLoadData(v,2)
			if v.reward == nil or v.reward == "" then
				--添加来自服务器的数据
				v.showType = "servernew"
				if #newServerData == 0 then
					-- dump("hxq servernew send")
					myRequire("game.activity.toNewServer.ToNewServerCmd")('new'):send()
				end
			else
				v.showType = "xml"
			end

			self.pageTwoData[#self.pageTwoData+1] = v			
		end
	end
	local function sortByOrder(a,b)
		return  tonumber(a.order) < tonumber(b.order)
	end
	table.sort(self.pageOneData,sortByOrder)
	table.sort(self.pageTwoData,sortByOrder)
	self.ui:setTableViewDataSource("m_oldServerTblView",self.pageOneData)
	self.ui:setTableViewDataSource("m_newServerTblView",self.pageTwoData)
end

--判断玩家是否绑定了平台账号
function ToNewServerChooseView:isAccountBind()
	local res = false
	local FB_USERID = "facebookUserID"
	local FB_USERNAME =	"FaceBook_Name"
	local GP_USERID = "googlePlayID"
	local GP_USERNAME = "googlePlayName"

	local m_facebookUid = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERID, "")
	local m_facebookName = CCUserDefault:sharedUserDefault():getStringForKey(FB_USERNAME,"")
	local m_googleplayId = CCUserDefault:sharedUserDefault():getStringForKey(GP_USERID,"")
	local m_googleplayName = CCUserDefault:sharedUserDefault():getStringForKey(GP_USERNAME,"")

	local isBind = false;
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local platFormBindInfo = playerInfo:toTable("m_platFormBindInfo")
	platFormBindInfo = platFormBindInfo["m_platFormBindInfo"]

	local bindId = ""
	local bindPf = ""
	for k,v in pairs(platFormBindInfo or {}) do
		bindPf = v:getProperty("bindPf")
		bindId = v:getProperty("bindId")
		if bindId ~= "" and bindPf ~= "" then
			isBind = true
			break
		end
	end
	
	if m_facebookUid == "" and m_facebookName == "" and m_googleplayId == "" and m_googleplayName == "" and not isBind then
		-- dump("hxq 未绑定任何账号")
		res = false
	else
		-- dump("hxq 绑定了")
		-- dump(bindId,"hxq bindId is")
		-- dump(bindPf,"hxq bindPf is")
		res = true
	end
	return res
end

function ToNewServerChooseView:onTouchBegan (x, y)
	
end

function ToNewServerChooseView:onTouchEnded (x, y)
	local isGuide = cc.UserDefault:getInstance():getBoolForKey("show_lucky_return_guide", true)

end

function ToNewServerChooseView:onPopupReturnClick()
	dump("hxq onPopupReturnClick")
	PopupViewController:call("removeAllPopupView")
end

function ToNewServerChooseView:onEnter ()
	MyPrint('ToNewServerChooseView:onEnter')
	local function onChooseRet ()
		self:call('closeSelf')
	end
	local handler = self:registerHandler(onChooseRet)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, 'ToNewServerChooseView:onChooseRet')
end

function ToNewServerChooseView:onExit ()
	MyPrint('ToNewServerChooseView:onExit')

	cc.UserDefault:getInstance():setBoolForKey("show_lucky_return_guide", false)
	cc.UserDefault:getInstance():flush()

	CCSafeNotificationCenter:unregisterScriptObserver(self, 'ToNewServerChooseView:onChooseRet')
end

function ToNewServerChooseView:onClickOldServer ()
	MyPrint('ToNewServerChooseView:onClickOldServer')
	self.index = 1
	self.ui.m_oldServerTblView:setVisible(true)
	self.ui.m_newServerTblView:setVisible(false)
	self.ui.m_BtnOldServer:setEnabled(false)
	self.ui.m_BtnNewServer:setEnabled(true)
	self.contentLabel1:setVisible(true)
	self.contentLabel2:setVisible(false)	
end

function ToNewServerChooseView:onClickNewServer ()
	MyPrint('ToNewServerChooseView:onClickNewServer')
	self.index = 2
	self.ui.m_oldServerTblView:setVisible(false)
	self.ui.m_newServerTblView:setVisible(true)
	self.ui.m_BtnNewServer:setEnabled(false)
	self.ui.m_BtnOldServer:setEnabled(true)
	self.contentLabel2:setVisible(true)
	self.contentLabel1:setVisible(false)
end

--开启活动
function ToNewServerChooseView:onClickActBtn( )
	local _type
	if self.index == 1 then
		_type = 1
	else
		local isBind = self:isAccountBind()
		--该账号没有绑定平台
		if isBind then
			_type = 2
		else
			_type = 3
		end
	end

	local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActAlertView"):create(_type)
	PopupViewController:addPopupView(view)
end

--说明
function ToNewServerChooseView:onClickInfoBtn(  )
	local _type
	if self.index == 1 then
		_type = 1
	else
		local isBind = self:isAccountBind()
		--该账号没有绑定平台
		if isBind then
			_type = 2
		else
			_type = 3
		end
	end
	local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnExplainView"):create(_type)
	PopupViewController:addPopupView(view)
	
end

function ToNewServerChooseView:onClickHelp ()
    local view = TipsView:call("create", getLang("176073"), 0)
    PopupViewController:addPopupView(view)
end

return ToNewServerChooseView

