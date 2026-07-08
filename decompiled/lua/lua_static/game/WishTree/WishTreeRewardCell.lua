-- @Author: yanwei
-- @Date: 2022-05-23 14:17:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-05-23 14:17:54
-- 许愿树奖励cell
local WishTreeRewardCell = class('WishTreeRewardCell', CCTableViewCell)

function WishTreeRewardCell:create()
    local cell = WishTreeRewardCell.new()
    CCBLoadFile('WishTreeRewardCell', cell)
    cell:initCell()
    return cell
end

function WishTreeRewardCell:initCell()
    self.m_btnGet:setSwallowsTouches(false)
    self.ctrl = require("game.WishTree.WishTreeController").getInstance()
end

function WishTreeRewardCell:refreshCell(info, idx)
    self.m_info = info
    self.m_lblTime:setString(getLang('561014', info.dayNum))--561014=第{0}日
    local isOpen = not not info.itemId
    self.m_lblLock:setVisible(not isOpen)
    self.m_nodeItem:setVisible(isOpen)
    if isOpen then
        -- 今天及之前
        local today = info.today
        local itemNum = tonumber(info.itemNum or 0)
        local rate = tonumber(info.rate or 0)
        self.m_lblNum1:setString(CC_ITOA_K(itemNum))
        local backNum = math.floor(itemNum*rate/100)
        self.m_lblNum2:setString(CC_ITOA_K(backNum))
        if today then
            self.m_lblNum2:setString('-')
        end

        self.m_nodeItem:removeAllChildren()
        local itemData = {quiz =1 ,itemId = info.itemId,type = 0}
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell( itemData)
        item:setAnchorPoint(ccp(0.5, 0.5))
        item:setScale(1)
        self.m_nodeItem:addChild(item)

        local gained = info.gained=='1'
        local btnText = gained and getLang("180015") or getLang("180014")
        local enable = not gained
        if itemNum == 0 then
            --未消耗
            enable = false
        end
        if today then
            btnText = getLang("180014")
            enable = false
        end
        CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, btnText)
        self.m_btnGet:setEnabled(enable)
    else
        self.m_lblLock:setString(getLang('101465'))--101465=未开启
        self.m_lblNum1:setString('-')
        self.m_lblNum2:setString('-')
        CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("180014"))
        self.m_btnGet:setEnabled(false)
    end
end

function WishTreeRewardCell:onClickReceive()
    -- 领取
    self.ctrl:reqHistoryReward(self.m_info.dayNum)
end

return WishTreeRewardCell