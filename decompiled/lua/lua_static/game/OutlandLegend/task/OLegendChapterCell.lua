-- 章节cell
local OLegendChapterCell = class("OLegendChapterCell",
    function()
        return cc.Layer:create()
    end
)
OLegendChapterCell.__index = OLegendChapterCell
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OLegendChapterDescCell = require("game.OutlandLegend.task.OLegendChapterDescCell")

function OLegendChapterCell:create(data)
    local ret = OLegendChapterCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendChapterCell.ccbi",0,nil,true)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendChapterCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function OLegendChapterCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    self.data.idx = idx
    self.hasShow = data.hasShow
    self.groupCells = {}
    local unFoldData = data.unFoldData
    self.ui.m_cellNode:setVisible(true)
    self.ui.m_listNode:setVisible(not table.isNilOrEmpty(unFoldData))

    local groupBgHeight = data.groupBgHeight
    local gSize = self.ui.m_groupsBg:getContentSize()
    local bannerPosY = table.isNilOrEmpty(unFoldData) and 0 or (groupBgHeight-110)
    self.ui.m_cellNode:setPositionY(bannerPosY)

    self.ui.m_chapterTxt:setString(getLang(self.data.name or ""))
    local bannerFrame = CCLoadSprite:call("getSF", self.data.image .. ".png")
    if bannerFrame then
        self.ui.m_bannerSpr:setSpriteFrame(bannerFrame)
    end
    local opacityNum = table.isNilOrEmpty(unFoldData) and 128 or 255
    self.ui.m_bannerSpr:setOpacity(opacityNum)
    self.ui.m_chapterIcon:setVisible(false)
    local frame = CCLoadSprite:call("getSF", self.data.icon .. ".png")
    if frame then
        self.ui.m_chapterIcon:setSpriteFrame(frame)
        self.ui.m_chapterIcon:setVisible(true)
    end
    self.ui.m_arrow:setRotation(self.hasShow and 90 or 0)
    self.ui.m_groupsBg:setVisible(self.hasShow)
    self.ui.m_groupsBg:setContentSize(cc.size(gSize.width, groupBgHeight-10)) 
    local redCount = OL_ChapterController:getChapterRedPtCountById(self.data.id)
    self.ui.m_redPt:setVisible(redCount>0)

    if not table.isNilOrEmpty(unFoldData) then
        -- 章节组任务
        self:initScrollView(unFoldData)
        -- 章节描述文本
        local desLabel = cc.Label:createWithSystemFont(getLang(unFoldData.desc), "Helvetica", 18, cc.size(540,0))
        desLabel:setColor(cc.c3b(119, 119, 119))
        self.ui.m_lbDesNode:removeAllChildren()
        local descHeight = desLabel:getContentSize().height
        self.ui.m_lbDesNode:addChild(desLabel)
        self.ui.m_lbDesNode:setPositionY(descHeight*0.5+50)

        local infoPosY = table.isNilOrEmpty(unFoldData.list) and 0 or (descHeight+87)
        self.ui.m_infoList:setPositionY(infoPosY)
    end
end

function OLegendChapterCell:initScrollView(unFoldData)
    local height = #unFoldData.list * 60
    local viewSize = CCSize(640, height)
    self.ui.m_infoList:removeAllChildren()
    self.ui.m_infoList:setContentSize(viewSize)
    
    local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_infoList:addChild(scrollView)
    scrollView:setContentSize(viewSize)
    self.m_scrollView = scrollView

    local unFoldData = self.data.unFoldData
    local height = 0
    for index=#unFoldData.list,1,-1 do
        local value = unFoldData.list[index]
        value.showPar = self.data.groupIdPar == value.id
        local node = OLegendChapterDescCell:create(value)
        node:refreshCell(value,index)
        self.m_scrollView:addChild(node)
        node:setPosition(cc.p(0, height))
        height = height + 60
        self.groupCells[value.id] = node
    end
    self.m_scrollView:setTouchEnabled(false)
end

function OLegendChapterCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_bannerSpr, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function OLegendChapterCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    gNotifierCenter:trigger("outlandLegend_ChapterCellClick", self.data)
end

return OLegendChapterCell
