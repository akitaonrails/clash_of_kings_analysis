--黎明酒馆 说明界面
local superClass = Drequire("game.FestivalActivities.FestivalActivitiesExplainView")
local FestivalActDawnTavernExplainView = class("FestivalActDawnTavernExplainView",superClass)


function FestivalActDawnTavernExplainView:create(text, params)
	local view = FestivalActDawnTavernExplainView.new()
	Drequire("game.FestivalActivities.FestivalActivitiesExplainView_ui"):create(view)
	if view:initView(text, params) then
		return view
	end
end

function FestivalActDawnTavernExplainView:initView(text, params)
    self.super.initView(self,text, params)
	local labelSize = self.contentLabel:getContentSize()
	local contentSize = self.ui.m_nodeDesc:getContentSize()
     
	local urlNode = cc.Node:create()
	local urlHeight = 0
	self.scrollView:addChild(urlNode)
	local tapHeight = 10
	if params and params.tip then
		local textStr = string.format("<s 20><c ffffffff>%s", getLang(params.tip or ""))
	    local tipLB= IFHyperlinkText:call("create", textStr,cc.size(470, 0), false, false)
	    urlNode:addChild( tipLB)
	    tipLB:setAnchorPoint(ccp(0,0))
	    urlHeight = urlHeight + tipLB:getContentSize().height + tapHeight
	    tipLB:setPosition(ccp(0,-urlHeight))
	end
	
    --添加网址
    if params and params.urlsType then
		for i,type in ipairs(params.urlsType) do
			local url = CCCommonUtilsForLua:call("getParamByGroupAndKey", "web_activity", "key", tostring(type), "link")
			local showText = string.format("<s 20><c 00ff00ff><h%s@1>", url)
			local label = IFHyperlinkText:call("create", showText,cc.size(470, 0), false, false)
			urlNode:addChild( label)
            label:setAnchorPoint(ccp(0,0))
			urlHeight = urlHeight + label:getContentSize().height + tapHeight
            label:setPosition(ccp(0,-urlHeight))
			local function onRegisterLink() self:showWeb(type) end
            local handlerlink = self:registerHandler(onRegisterLink)
            label:call("SetHyperlinkTextClickLuaCallback", handlerlink)
		end
		
	end

    local height = urlHeight +  labelSize.height 
    self.scrollView:setContentSize(cc.size(contentSize.width,height ))
	self.contentLabel:setPositionY(height - labelSize.height)
	urlNode:setPositionY(height - labelSize.height)
    local viewSize = self.scrollView:getViewSize()
    if height < contentSize.height then
        self.scrollView:setTouchEnabled(false)
    else
        self.scrollView:setTouchEnabled(true)
    end
    self.scrollView:setContentOffset(CCPoint(0, viewSize.height - height))

	return true
end
function FestivalActDawnTavernExplainView:showWeb(type)
	local view = Drequire("game.FestivalActivities.FestivalActWebView"):create(nil, type)
    PopupViewController:addPopupView(view)
end

return FestivalActDawnTavernExplainView