--老国王图鉴
local OLegendReportTJCell = class("OLegendReportTJCell",
    function()
        return cc.Layer:create()
    end
)
OLegendReportTJCell.__index = OLegendReportTJCell
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()

function OLegendReportTJCell:create(data)
    local ret = OLegendReportTJCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendReportTJCell.ccbi",0,nil,true,{"onGetRewardClick"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendReportTJCell:initView(data)
    self.m_rewardData = {}
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function OLegendReportTJCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    self.data.idx = self.idx
    self.showType = data.showType
    self.hasShow = data.hasShow
    local cfg = data.cfg
    self.rewardId = cfg.collects_reward
    local unFoldData = data.unFoldData
   
    local groupBgHeight = data.groupBgHeight
    local gSize = self.ui.m_groupsBg:getContentSize()
    local bannerPosY = table.isNilOrEmpty(unFoldData) and 0 or (groupBgHeight-105)
    self.ui.m_cellNode:setPositionY(bannerPosY)
    self.ui.m_cellNode:setVisible(true)
    self.ui.m_selectSpr:setVisible(not table.isNilOrEmpty(unFoldData))
    self.ui.m_listNode:setVisible(not table.isNilOrEmpty(unFoldData))
    self.ui.m_rewards:removeAllChildren()

    self.ui.m_lblName:setString(getLang(cfg.name or ""))
    local bannerFrame = CCLoadSprite:call("getSF", cfg.banner .. ".png")
    if bannerFrame then
        self.ui.m_bannerSpr:setSpriteFrame(bannerFrame)
    end
    self.ui.m_bannerSpr:setScale(0.97)
    local opacityNum = table.isNilOrEmpty(unFoldData) and 128 or 255
    self.ui.m_bannerSpr:setOpacity(opacityNum)
    self.ui.m_lblPro:setString(string.format("%d/%d", data.progress, data.targetNum))
    self.ui.m_rewardBtn:setVisible(true)
    for index = 0, 2 do
        self.ui["m_boxSpr"..index]:setVisible(tonumber(data.receives) == index)
        CCCommonUtilsForLua:call("setSpriteGray",self.ui["m_boxSpr0"],true)
    end
    self:addRewardParticle(data)
    self.ui.m_yesSpr:setVisible(data.receives ~= "0")
    local yesPosX =  self.ui.m_lblPro:getPositionX() - self.ui.m_lblPro:getContentSize().width
    -- self.ui.m_yesSpr:setPositionX(yesPosX)
    self.ui.m_groupsBg:setContentSize(cc.size(gSize.width,groupBgHeight-10)) 
    self.ui.m_groupsBg:setVisible(self.hasShow)
    
    if not table.isNilOrEmpty(unFoldData) then
        local desLabel = cc.Label:createWithSystemFont(getLang(unFoldData.desc), "Helvetica", 18, cc.size(540,0))
        desLabel:setColor(cc.c3b(119, 119, 119))
        self.ui.m_lbDesNode:removeAllChildren()
        local descHeight = desLabel:getContentSize().height
        self.ui.m_lbDesNode:addChild(desLabel)
        self.ui.m_lbDesNode:setPositionY(descHeight*0.5+40)

        self.m_rewardData = unFoldData.list
        local originSize = self.ui.m_rewards:getContentSize()
        local vHeight = math.ceil(#self.m_rewardData / 4)*100
        local listSize = cc.size(originSize.width, vHeight)
        self:initTableViewNode(listSize)
        self.m_rewardTableView:reloadData()
        local descPosY = table.isNilOrEmpty(self.m_rewardData) and 0 or (vHeight+30)
        self.ui.m_descNode:setPositionY(descPosY)
    end
end

function OLegendReportTJCell:initTableViewNode(listSize)
    self.ui.m_rewards:setContentSize(listSize)
    self.ui.m_rewards:setPositionY(listSize.height*0.5+25)
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
    self.m_rewardTableView:setDelegate(delegate)
    self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_rewardTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_rewards:addChild(self.m_rewardTableView)
    self.m_rewardTableView:setPositionX(30)
    self.m_rewardTableView:setTouchEnabled(false)

    self.m_rewardTableView:reloadData()
end

function OLegendReportTJCell:addRewardParticle(data)
    self.ui.m_particleNode:removeAllChildren()
    self.ui.m_particleNode2:removeAllChildren()
    if data.receives ~= "1" then
        return
    end
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        particle:setScale(0.7)
        self.ui.m_particleNode:addChild(particle)
    end

    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setPositionType(1)
    particle2:setScale(0.7)
    self.ui.m_particleNode2:addChild(particle2)
end

-------------- OLegendReportItemCell start ----------------
local OLegendReportItemCell = class("OLegendReportItemCell",
	function()
		return cc.Layer:create()
	end
)

function OLegendReportItemCell:create(data)
	local node = OLegendReportItemCell.new()
    utils.getExtendClass( "Template_ui" ):create(node,"OLegendReportItemCell.ccbi",0,nil,true)
	if node:initNode(data) then
		return node
	end
end

function OLegendReportItemCell:initNode(data)
	self:setData(data)

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	return true
end

function OLegendReportItemCell:setData(data)
    self.data = data
    local cfg = data.cfg
    local unlockState = data.winNum and data.winNum > 0
    local pic = unlockState and cfg.icon or 'icon_oLegend_enemy_default'
    local iconFrame = CCLoadSprite:call("getSF", pic .. ".png")
    if iconFrame then
        self.ui.m_icon:setSpriteFrame(iconFrame)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon, 75, true)
    -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_icon,  not unlockState)
end

function OLegendReportItemCell:onTouchBegan(x, y)
	if (isTouchInside(self.ui.m_touchBg, x, y)) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
        return true
	end
	return false
end

function OLegendReportItemCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
    gNotifierCenter:trigger("outlandLegend_openTjDetail", self.data)
end
-------------- OLegendReportItemCell end ----------------

function OLegendReportTJCell:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]
	if not cell then
        local node = OLegendReportItemCell:create(data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
    local node = cell:getChildByTag(666)
	if node then node:setData(data) end
	return cell
end

local gridRowNum = 4
function OLegendReportTJCell:numberOfCellsInTableView(tab)
    local cellNum = #self.m_rewardData
	return math.floor(cellNum /gridRowNum + (cellNum % gridRowNum == 0 and 0 or 1))
end

function OLegendReportTJCell:numberOfGridsInCell(tab)
	return gridRowNum
end

function OLegendReportTJCell:gridSizeForTable(tab)
	return 110, 100
end

function OLegendReportTJCell:onGetRewardClick()
    if self.data.receives ~= "1" then
        if not string.isNilOrEmpty(self.rewardId) then
            local view = Drequire("commonView.RewardListShowView"):create({
                rewardId = self.rewardId, 
            })
            PopupViewController:call("addPopupView", view)
            GlobalData:call("requestRewardData", self.rewardId)
        end
        return
    end
    self.ui.m_rewardBtn:setTouchEnabled(false)
    OLegendReportController:reqGetTjCollectReward(self.data.id)
end

function OLegendReportTJCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_bannerSpr, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function OLegendReportTJCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    gNotifierCenter:trigger("outlandLegend_TJCellClick", self.data)
end

return OLegendReportTJCell