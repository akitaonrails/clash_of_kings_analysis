-------------------------------------------- UserRewardCell Start --------------------------------------------
local UserRewardCell = class("UserRewardCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function UserRewardCell:create(idx)
    local ret = UserRewardCell.new()
    Drequire("game.activity.UserReward.UserRewardCell_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function UserRewardCell:refreshCell(info , idx)
    self.m_info = info
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 58, self.ui.m_nameLabel, self.ui.m_numLabel)
end

function UserRewardCell:onEnter()
end

function UserRewardCell:onExit()
end

function UserRewardCell:onTouchBegan(x, y)
    -- dump(" UserRewardCell:onTouchBegan ~~~~~ ")
    self.touchMoved = true
    if self.m_info.touchFunc
        and tonumber(self.m_info.type) == RewardTypeConfig.R_GOODS 
        and touchInside(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_contentNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self.touchItem = self.m_info
        local newPos = self:convertToNodeSpace(cc.p(x, y))
        self.m_info.touchFunc(true, self.touchItem, x, y)
        return true
    end

    return false
end

function UserRewardCell:onTouchMoved(x, y)
    -- dump(" UserRewardCell:onTouchMoved ~~~~~ ")
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchMoved = true
        self.m_info.touchFunc(false)
        self.touchItem = false
    end
end

function UserRewardCell:onTouchEnded(x, y)
    -- dump(" UserRewardCell:onTouchEnded ~~~~~ ")
    if self.touchMoved == false then
        if self.touchItem then
            self.m_info.touchFunc(false)
            self.touchItem = false
        end
    end
end



-------------------------------------------- UserRewardCell End --------------------------------------------

return UserRewardCell