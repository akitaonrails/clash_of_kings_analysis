-- @Author: yanwei
-- @Date: 2022-06-20 17:10:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-20 17:10:30
-- 进度宝箱Node
local CommonProgressNode = Drequire('game.CommonPopup.CommonProgressNode')
local LordTaskProgressNode = class('LordTaskProgressNode', CommonProgressNode)

local GRAY="0"
local OPEN="1"
local PURPLE="2"
local GRAY_AND_OPEN="3"

function LordTaskProgressNode:setBoxState()
    -- 设置宝箱状态
    local data = self.data
    self.m_rewardId = data.reward
    XEvtTimer:getRewardById(self.m_rewardId,  function (rwdData, rewardId)
        if rewardId ~= self.m_rewardId then
            return
        end
        if not rwdData then
            return
        end
        if #rwdData<=0 then
            return
        end
        local info = rwdData[1]
        local itemId = info.value.id
        local picStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
        local sprs = {self.m_boxClose, self.m_boxOpen}
        local num = info.value.num
        for i,v in ipairs(sprs) do
            v:setSpriteFrame(CCLoadSprite:loadResource(picStr))
            local size = v:getContentSize()
            local lbl = CCLabel:create()
            lbl:setSystemFontSize(18)
            lbl:setAnchorPoint(cc.p(0, 0.5))
            v:addChild(lbl)
            lbl:setPosition(cc.p(size.width-30, 20))
            lbl:setString('x'..(num or ''))
            lbl:setScale(1/v:getScale())
        end
    end)

    if data.state == GRAY then
		self.m_boxClose:setVisible(true)
		-- CCCommonUtilsForLua:call("setSpriteGray", self.m_boxClose, true)
	elseif data.state == OPEN then
		self.m_boxOpen:setVisible(true)
        local check = CCLoadSprite:createSprite('lordTask_check.png')
        check:setScale(3)
        self.m_boxOpen:addChild(check)
        local size = self.m_boxOpen:getContentSize()
        check:setPosition(cc.p(size.width/2, size.height/2))
	elseif data.state == PURPLE then
		self.m_boxClose:setVisible(true)
		if not data.dontGetRewardButShow then
			self:addParticle()
		end
		-- CCCommonUtilsForLua:call("setSpriteGray", self.m_boxClose, false)
	elseif data.state == GRAY_AND_OPEN then
		self.m_boxOpen:setVisible(true)
		-- CCCommonUtilsForLua:call("setSpriteGray", self.m_boxOpen, true)
	end
end

return LordTaskProgressNode