-- 福利礼盒活动 node

local WelfareGiftBoxNode = class("WelfareGiftBoxNode", function()
    return cc.Layer:create()
end)

function WelfareGiftBoxNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "WelfareGiftBoxNode.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function WelfareGiftBoxNode:refreshCell( info, idx )
    self.ui.m_layerGray:setVisible(not info.isCur)
    local isUnlock = not info.isCur and info.isUp
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_bg1, isUnlock)
    self.ui.m_lockDes:setVisible(isUnlock)
    self.ui.m_lockDes:setString(getLang("350071"))
    local sf = utils.getSafeSpriteFrame( info.picSmall, "blankFrame.png" )
    self.ui.m_bg1:setSpriteFrame(sf)
    self.ui.m_bg1:setScale(97 / self.ui.m_bg1:getContentSize().width)
    self.ui.m_sprJiantou:setVisible(not info.isLast)
    self:getRewardArr(info.param1, info.param2)

    self.ui.m_nodeAni:removeAllChildren()
    if info.isCur then 
        for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
            particle:setScale(1.05)
            self.ui.m_nodeAni:addChild(particle, -1)
        end
    end

end

function WelfareGiftBoxNode:getRewardArr(param1, param2)
    self.rewardArr = {}
    local tbl1 = string.split(param1, "|")
    local tbl2 = string.split(param2, "|")

    local rwd1 = {
        data = {},
        title = "9461632",
        hideIcon = true
    }
    for k, v in ipairs (tbl1) do
        local rdArr = string.split(v, ";")
        if #rdArr == 2 then
            rwd1.data[rdArr[1]] = {
                type = "7",
                value = {
                    id = rdArr[1],
                    num = rdArr[2],
                }
            }
        end
    end

    local rwd2 = {
        data = {},
        title = "9461633",
        hideIcon = true
    }
    for k, v in ipairs (tbl2) do
        local rdArr = string.split(v, ";")
        if #rdArr == 2 then
            rwd2.data[rdArr[1]] = {
                type = "7",
                value = {
                    id = rdArr[1],
                    num = rdArr[2],
                }
            }
        end
    end

    table.insert(self.rewardArr, rwd1)
    table.insert(self.rewardArr, rwd2)
end

function WelfareGiftBoxNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function WelfareGiftBoxNode:onTouchBegan(x, y)
    self.touchType = nil
    self.m_touchPos = ccp(x, y)
    if touchInside(self.ui.m_bg1, x, y) then
        self.touchType = 1
        self.m_isMove = false
    end
    return true
end

function WelfareGiftBoxNode:onTouchMoved(x, y)
    if isTouchInside(self.ui.m_bg1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function WelfareGiftBoxNode:onTouchEnded(x, y)
    if self.touchType == 1 and self.m_isMove == false then
        local view = Drequire("game.activity.WelfareGiftBox.WelfareGiftBoxPreRwdView"):create(self.rewardArr, "9461631")
        PopupViewController:addPopupView(view)
    end
end

return WelfareGiftBoxNode