-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 捐献Cell

local ThroneRebuildDonateCell = class("ThroneRebuildDonateCell", cc.TableViewCell)
function ThroneRebuildDonateCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"ThroneRebuildDonateCell.ccbi",0,nil,true,
    {'onClickUseBtn','onClickMoreBtn'})
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_moreBtn, getLang("102162"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("102137"))
end

function ThroneRebuildDonateCell:refreshCell(info , idx)
    self.info = info
    local desc = ""
    local name = CCCommonUtilsForLua:call("getNameById", tostring(info.itemId))
    self.ui.m_nameLabel:setString(name)
    desc = CCCommonUtilsForLua:call("getPropById", tostring(info.itemId), "description")
    
    local  itemData = {}
    itemData.type = 0
    itemData.itemId = info.itemId 
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_picNode, 78, nil, nil, nil, true)
    self.ui.m_numLabel:setString(info.num)
    
    self.ui.m_useBtn:setVisible(getToolCount(info.itemId) > info.num)
    self.ui.m_moreBtn:setVisible(getToolCount(info.itemId) <= info.num)

    --创建描述
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    if not  self.scrollView then
        self.scrollView = cc.ScrollView:create()
        self.scrollView:setViewSize(viewSize)
        self.scrollView:setPosition(CCPoint(0,0))
        self.scrollView:setScale(1.0)
        self.scrollView:ignoreAnchorPointForPosition(true)
        self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.scrollView:setClippingToBounds(true)
        self.scrollView:setBounceable(true)
        self.ui.m_nodeDesc:addChild(self.scrollView)  
        self.desLabel = cc.Label:createWithSystemFont(getLang(desc), "Helvetica", 19, cc.size(viewSize.width,0))
        self.desLabel:setColor(cc.c3b(218, 198, 136))
        self.scrollView:addChild(self.desLabel)
    end
    self.desLabel:setString(getLang(desc))
    self.scrollView:setContentSize(self.desLabel:getContentSize())
    self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))
    self.scrollView:setTouchEnabled(viewSize.height < self.desLabel:getContentSize().height)
end

function ThroneRebuildDonateCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.ThroneRebuild.ThroneRebuildMgr").getInstance()
    end
    return self.m_mgrIns
end

function ThroneRebuildDonateCell:onClickUseBtn( )
    local  data = {}
    data.itemId = self.info.itemId
    data.minNum = 1
    data.maxNum = math.floor(getToolCount(self.info.itemId)/self.info.num)
    data.content = "52045270"
    data.contentNum = self.info.score
    data.content1 = "52045269;"..self.info.num
    data.btn1Name = getLang("52045268").."x"..data.maxNum
    data.btn2Name = getLang("52045267")
    
    data.okCallBack = function (num)
        local curView = PopupViewController:call("getCurrentPopupView")  
        PopupViewController:call("removePopupView", curView)
        self:getMgrIns():reqDonate(self.info.itemId, num * self.info.num)     
    end

    data.cancelCallBack = function ( ... )		
        local curView = PopupViewController:call("getCurrentPopupView")  
        PopupViewController:call("removePopupView", curView)
        self:getMgrIns():reqDonate(self.info.itemId, data.maxNum * self.info.num)    
    end

    local view = Drequire("game.EastRoad.DonateItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)     
end

function ThroneRebuildDonateCell:onClickMoreBtn()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.info.itemId))
    PopupViewController:call("addPopupView", view)
end

return ThroneRebuildDonateCell