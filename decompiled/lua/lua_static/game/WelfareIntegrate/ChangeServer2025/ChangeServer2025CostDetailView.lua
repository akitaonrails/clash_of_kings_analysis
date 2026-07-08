local ChangeServer2025CostDetailView = class("ChangeServer2025CostDetailView", PopupBaseView)
local itemDataId = 211094
function ChangeServer2025CostDetailView:create(mySercverRank)
	local view = ChangeServer2025CostDetailView.new()
	Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostDetailView_ui"):create(view, 0)
	if view:initView(mySercverRank)  then return view end
end

function ChangeServer2025CostDetailView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_secTableView", "game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostDetailCell", 1, 5, "ChangeServer2025CostDetailCell")
end

function ChangeServer2025CostDetailView:initView(mySercverRank)
   
    self.myRank = mySercverRank or -1
    self.m_itemCostInfo = {}
    self.ui.m_labelTitle:setString(getLang("383023"))
    self.ui.m_descPower:setString(getLang("383024"))
    self.ui.m_descNum:setString(getLang("383025"))
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()

    self.ui.m_descMyrank:setString(getLang("383026",self.myRank))

    local sourceData = self.ctrl:getChangeSreverCostCfg()
    self:addRankInfo(sourceData)
    -- local sourceData = {{"id",1},{"uid",123456789},{"name","testName"},{"actId",actId},{"serverId",serverId}, {"power",power}, {"remainNum",remainNum}}
    self.ui:setTableViewDataSource("m_secTableView", self.m_itemCostInfo)

    self.ui.m_iconNode:removeAllChildren(true)
	CCCommonUtilsForLua:createGoodsIcon(itemDataId, self.ui.m_iconNode, CCSize(50, 50))
	self.ui.m_iconNode:removeChildByTag(GOODS_BG_TAG)

    registerTouchHandler(self)
    self:setTouchEnabled(true)

	return true
end

function ChangeServer2025CostDetailView:addRankInfo( sourceData )
    -- local myRankPos = self.ctrl:getRankCostPos(self.myRank)
    local myRankPos = self.myRank >= #sourceData and #sourceData or self.myRank
    for index, value in ipairs(sourceData) do
        value.myRankPos = myRankPos - 1 
    end
    self.m_itemCostInfo = sourceData
end

function ChangeServer2025CostDetailView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function ChangeServer2025CostDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x ,y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ChangeServer2025CostDetailView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

return ChangeServer2025CostDetailView
