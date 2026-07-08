local MailRewardPreviewCell = class("MailRewardPreviewCell", function()
    return cc.Layer:create()
end)

MailRewardPreviewCell.__index = MailRewardPreviewCell
function MailRewardPreviewCell:create(type, total, value)
    local ret = MailRewardPreviewCell.new()
    if ret:init(type, total, value) == false then
    	return nil
    end
    return ret
end

function MailRewardPreviewCell:init(type, total, value)
    self.m_type = type
    self.m_total = total
    self.m_value = value
    
    --初始化界面
    MyPrint("DetectePlayerInfoCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/NEW_MailRewardCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("DetectePlayerInfoCell loadccb error")
        return false
    end

    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

    self:refreshView()
	return true
end

function MailRewardPreviewCell:refreshView()
    if self.m_value == nil then
        self.m_valueLabel:setVisible(false)
    end

    if self.m_type == RewardTypeConfig.R_GOODS then
        CCCommonUtilsForLua:call("createGoodsIcon", self.m_total, self.m_picNode, CCSize(37, 37))
    else
        local pic = RewardController:call("getPicByType", self.m_type, self.m_total)
        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 37, true)
        self.m_picNode:addChild(spr)
    end

    local nameStr = RewardController:call("getNameByType", self.m_type)
    self.m_nameLabel:setString(nameStr)
    self.m_totalLabel:setString(CC_CMDITOA(self.m_total))
    
    if (tonumber(self.m_value) or -1) >= 0 then
        self.m_valueLabel:setString(CC_CMDITOA(self.m_value).."+")
    end
end

return MailRewardPreviewCell