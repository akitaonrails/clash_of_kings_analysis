local WORLD_MINE_GET_REWARD = "neutral.score.reward.receive"
local NOTICE_WORLD_MINE_GET_REWARD = "NOTICE_WORLD_MINE_GET_REWARD"

-------------------------------------------- WorldMineRankPointCell Start --------------------------------------------
local WorldMineRankPointCell = class("WorldMineRankPointCell", function()
    return cc.Layer:create()
end)

function WorldMineRankPointCell:create(idx)
    local ret = WorldMineRankPointCell.new()
    Drequire("game.city.WorldMineRankPointCell_ui"):create(ret)
    return ret
end

function WorldMineRankPointCell:refreshCell(info , idx)
	self.idx = idx
	self.m_rewardId = tonumber(info.buttonIndex)
	self.ui.m_curPointLbl:setString(info.buttonReward)
	self.ui.m_progress:setVisible(false)
	self.ui.m_progress:setScaleX(0)
	local delta = tonumber(info.myScore) - tonumber(info.buttonRewardMin)
	local all = tonumber(info.buttonReward) - tonumber(info.buttonRewardMin)
	local scaleX = delta /  all 
	scaleX = math.min(math.max(scaleX , 0) , 1)
	self.ui.m_progress:setScaleX(scaleX)
	self.ui.m_progress:setVisible(true)
	if tonumber(info.isGet) == 1 then
		self.ui.m_rewardEmptySp:setVisible(true)
		self.ui.m_rewardSp:setVisible(false)
	else
		self.ui.m_rewardEmptySp:setVisible(false)
		self.ui.m_rewardSp:setVisible(true)
	end
	self.ui.node_particle:removeAllChildren()
	if tonumber(info.myScore) >= tonumber(info.buttonReward) and tonumber(info.isGet) == 0 then
		local prefix = "Feedback_"
		local count = 4
		for i = 2, count do
			local particle = ParticleController:call("createParticle", prefix .. i)
			particle:setPositionType(1)
			self.ui.node_particle:addChild(particle)
		end
		local particle2 = ParticleController:call("createParticle", "Feedback_1")
		particle2:setPositionType(1)
		self.ui.node_particle:addChild(particle2)
	end
end

function WorldMineRankPointCell:onEnter()
end

function WorldMineRankPointCell:onExit()
end

function WorldMineRankPointCell:onClickGetReward(  )
	-- 矿脉优化 点击宝箱改为定位到奖励，之前的手动领奖逻辑改为自动发奖
	local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.idx), 'idx')
    CCSafeNotificationCenter:postNotification("NOTICE_JUMP_TO_REWARD_TABLE", dict)
    -- local getRewardRankCommand = Drequire("game.command.WorldMineGetRewardCommand")
    -- local cmd = getRewardRankCommand:create(WORLD_MINE_GET_REWARD, NOTICE_WORLD_MINE_GET_REWARD , tonumber(self.m_rewardId))
    -- cmd:send()
end
-------------------------------------------- WorldMineRankPointCell End --------------------------------------------

return WorldMineRankPointCell