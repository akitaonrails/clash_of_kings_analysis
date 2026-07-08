local QueenWorldCupTaskListView = class("QueenWorldCupTaskListView",
	function() 
		return cc.Layer:create()
	end
)

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupTaskListView:create()
	local view = QueenWorldCupTaskListView.new()
	Drequire("game.QueenWorldCup.QueenWorldCupTaskListView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function QueenWorldCupTaskListView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self:initData()
	return true
end

function QueenWorldCupTaskListView:initData()
	qwcCtl:getClientConfig()
	self.m_data = {}
	local access_way = qwcCtl.m_clientData.tab1.access_way 
	if access_way and access_way ~= "" then
		local accessArr = string.split(access_way, "|")
		for i=1, #accessArr do
			local one_access = accessArr[i]
			local configArr = string.split(one_access, ";")
			local oneData = {
				dialogId = configArr[1],
				getNum = configArr[2]
			}
			table.insert( self.m_data, #self.m_data + 1, oneData )
		end
	end
	self:setView()
end

function QueenWorldCupTaskListView:setView()
	if qwcCtl.m_curStateData then 
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGotoSignUp, getLang(qwcCtl.m_curStateData.btnTxt))
	end
	self:addRuleContent()
	self:setBuyInfo()
	self:setTaskList()
end

function QueenWorldCupTaskListView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("623551"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function QueenWorldCupTaskListView:setBuyInfo()
	self.m_buyLeft = 1000
	self.m_itemId = 36001677
	local info = ToolController:call("getToolInfoByIdForLua", self.m_itemId)
	self.url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
	self.title = info:call("getName")
	self.des = getLang(info:getProperty("des"))
	self.m_price = info:getProperty("price")
	self.color = info:getProperty("color")

	local frameIcon = CCLoadSprite:call("loadResource", self.url)
    if frameIcon then
        self.ui.m_sprIcon:setSpriteFrame(frameIcon)
	end
	self.ui.m_lbl3:setString(tostring(self.m_price))
end

function QueenWorldCupTaskListView:setTaskList()
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
end

function QueenWorldCupTaskListView:onClickBuy()
	local ShopMallController = require("game.shop.ShopMallController")
	ShopMallController.showBuyTicketView(ShopMallController.getTicketType().QueenWorldCupTicket, function ( tbl )
		local param = ShopMallController.prepareParam(tbl)
		local tView = Drequire("game.shop.StoreBuyTicket"):create(param,tbl,true)
		PopupViewController:call("addPopupView", tView) 
	end)
end

function QueenWorldCupTaskListView:onClickGotoSignUp()
	if qwcCtl.m_curStateData then 
		local urlKey = qwcCtl.m_curStateData.urlKey
		local view = Drequire("game.activity.web.WebActivityView"):create(nil, urlKey)
		PopupViewController:addPopupInView(view)
		GlobalData:call("shared"):setProperty("paramStrFromShareUrl", "")
	end
end

function QueenWorldCupTaskListView:onEnter()
	
end

function QueenWorldCupTaskListView:onExit()
	
end

return QueenWorldCupTaskListView