--@Description: 经验道具列表Cell
local Glory6StrengthenExpCell = class("Glory6StrengthenExpCell",function ()
    return CCTableViewCell:new()
end)
local Glory6Manager = require("game.Glory6.Glory6Manager")
function Glory6StrengthenExpCell:create()
    local cell = Glory6StrengthenExpCell.new()
    Drequire("game.Glory6.Glory6StrengthenExpCell_ui"):create(cell)
    return cell
end

function Glory6StrengthenExpCell:refreshCell(info,idx)
    self.tinfo = info.tinfo
    self.id = self.tinfo:getProperty("itemId")
    self.uuid = self.tinfo:getProperty("uuid")
    self.parent = info.parent
    self.currentNum = self.tinfo:call("getCNT")
    self.expValue = self.tinfo:getProperty("para1")
    self.origonSkillId = info.origonSkillId
    local nowSkillList = Glory6Manager.armyData[self.origonSkillId]
    self.nowSkillId = nowSkillList.nowSkillId
    self.nowLevel = tonumber(nowSkillList.level)
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.id), self.ui.m_picNode, CCSizeMake(100, 100))
    self.ui.m_numLabel:setString(self.currentNum)
    self.ui.m_nameLabel:setString(self.tinfo:call("getName"))

    local desc = getLang(self.tinfo:getProperty("des"))
    --创建描述
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    if not self.scrollView then
    	self.scrollView = cc.ScrollView:create()
		self.scrollView:setViewSize(viewSize)
		self.scrollView:setPosition(CCPoint(0,0))
		self.scrollView:setScale(1.0)
		self.scrollView:ignoreAnchorPointForPosition(true)
		self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.scrollView:setClippingToBounds(true)
        self.scrollView:setBounceable(true)
		self.ui.m_nodeDesc:addChild(self.scrollView)  

		self.desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 19, cc.size(viewSize.width,0))
	    self.desLabel:setColor(cc.c3b(218, 198, 136))
	    self.scrollView:addChild(self.desLabel)

    end
    self.desLabel:setString(desc)
 
	self.scrollView:setContentSize(self.desLabel:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))

    local para2 = string.split(self.tinfo:getProperty("para2"),"|") --限制等级左闭右开
    self.limitLeft = tonumber(para2[1])
    self.limitRight = tonumber(para2[2])
    self.ui.m_useBtn:setEnabled(true)
    if self.currentNum > 0 then
        self.ui.m_moreBtn:setVisible(false)
        self.ui.m_useBtn:setVisible(true)
    else
        self.ui.m_moreBtn:setVisible(true)
        self.ui.m_useBtn:setVisible(false)
    end
end

function Glory6StrengthenExpCell:onClickUseBtn()
    if Glory6Manager.getStrenType(self.nowSkillId) == StrenType.TopMax then
        LuaController:flyHint("", "", getLang("5000093"))
    elseif Glory6Manager.getStrenType(self.nowSkillId) == StrenType.tempMax then
        LuaController:flyHint("", "", getLang("5000094"))
    elseif self.nowLevel < self.limitLeft or self.nowLevel >= self.limitRight then
        LuaController:flyHint("", "", getLang("9711205",self.limitLeft,self.limitRight))
    else
        self.parent:reqStrengthByExp(self.uuid)
        self.ui.m_useBtn:setEnabled(false)
    end
end

function Glory6StrengthenExpCell:onClickMoreBtn()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.id)
    PopupViewController:call("addPopupView", view)
    -- PopupViewController:call("addPopupView", ItemGetMethodView:create(self.id))
end

return Glory6StrengthenExpCell