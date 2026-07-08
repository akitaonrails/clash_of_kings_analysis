-- 福利宝箱奖励预览
local WelfareGiftBoxPreRwdView = class("WelfareGiftBoxPreRwdView", Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreView"))

function WelfareGiftBoxPreRwdView:ctor(rwdData, title)
	self.m_rewardData = rwdData
	self.m_title = title
	self.isHighPayed = true
	self.isSuperPayed = true
end

function WelfareGiftBoxPreRwdView:create(rwdData, title)
	local view = WelfareGiftBoxPreRwdView.new(rwdData, title)
	Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreView_ui"):create(view, 1)
	if view:initView() then return view end
end

function WelfareGiftBoxPreRwdView:getSingleRoundData()
    self.showData = {}
    local rewardData = {}

    local function doRefresh()
        if #self.sourceData == #rewardData then
            for k, v in ipairs (self.sourceData or {}) do
                for kk, vv in ipairs (rewardData or {}) do
                    if v.rank == vv.rank then
                        table.insert(self.showData, { title2 = getLang(v.name), open = self.showTitle == getLang(v.name) })
                        if self.showTitle == getLang(v.name) then
                            for _, reward in ipairs(vv.rwdData or {}) do
                                table.insert(self.showData, reward)
                            end
                        end
                    end
                end    
            end
        end
	end
    
	XEvtTimer:getMultiReward(self.rewards, function()
        for k, v in ipairs(self.sourceData or {}) do
        	XEvtTimer:getRewardById(self.rewards[k], function(rwdData)
                local perRwd = {
                    rank = v.rank,
                    rwdData = rwdData,
                }
                table.insert(rewardData, perRwd)
        	end)
        end

        doRefresh()
	end)
end

function WelfareGiftBoxPreRwdView:onEnter()
    
end

function WelfareGiftBoxPreRwdView:onExit()
    
end

return WelfareGiftBoxPreRwdView