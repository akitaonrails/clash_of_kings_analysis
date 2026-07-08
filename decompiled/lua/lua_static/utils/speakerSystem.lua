-- @Author: tangwen
-- @Desc:   喇叭提示
-- @Note:   None

local speakerSystem = class("speakerSystem",require("game.CommonPopup.GoldBoxView").GoldBoxFlySystem)
utils.speakerSystem = speakerSystem

function speakerSystem:create(dataList,makeLangFunc,fs)
    local ret = speakerSystem.new()
    ret.m_makeLangFunc = makeLangFunc
    ret.m_fs = fs
    if ret:init(dataList) == false then
        return nil
    end
    return ret
end

function speakerSystem:resetData( dataList )
    if not table.isNilOrEmpty(dataList) then
        self.m_dataList = dataList
    end
end

function speakerSystem:refreshCell()
    local posX = self.m_bg:getContentSize().width
    local nodesize = self.m_bg:getContentSize()
    self.contentNode = cc.Node:create()
    self.clipNode = CCClipNode:call("create",nodesize.width, nodesize.height)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0.5, 0.5))
    self.clipNode:setPosition(cc.p(0, 0))
    self.clipNode:addChild(self.contentNode)
    self.m_container:addChild(self.clipNode)
    local fs = self.m_fs
    for i,v in ipairs(self.m_dataList) do
        local txt = self.m_makeLangFunc and self.m_makeLangFunc(v) or getLang(v.dialog,unpack(v.para))
        local noticeLabel = cc.Label:createWithSystemFont(txt, "Helvetica", 18, cc.size(0.0,0))
        noticeLabel:setPosition(cc.p(posX, 25))
        posX = posX + noticeLabel:getContentSize().width + 100
        noticeLabel:setAnchorPoint(cc.p(0, 0.5))
        self.contentNode:addChild(noticeLabel)
        if fs and fs.color then
            noticeLabel:setColor(fs.color)
        end
    end
    local moveBy1 = cc.MoveBy:create(#self.m_dataList * 9, ccp(-posX, 0))
    local function callback() self:replaceNotice() end
    local funcall = cc.CallFunc:create(callback)
    local seq = cc.Sequence:create(moveBy1, funcall)
    local action = cc.RepeatForever:create(seq)
    self.contentNode:runAction(action)

    self.clipNode:setZOrder(999)
    self.contentNode:setZOrder(999)
end

return speakerSystem