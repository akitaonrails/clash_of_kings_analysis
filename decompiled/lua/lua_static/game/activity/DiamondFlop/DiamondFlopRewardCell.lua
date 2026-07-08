--钻石翻牌活动  奖励详情cell

local DiamondFlopRewardCell = class("DiamondFlopRewardCell", function()
    return CCTableViewCell:new() 
end)

function DiamondFlopRewardCell:create()
    local view = DiamondFlopRewardCell.new()
     Drequire("game.activity.DiamondFlop.DiamondFlopRewardCell_ui"):create(view, 0)
    return view
end
function DiamondFlopRewardCell:refreshCell( info, idx )
  ---背景
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(info.flagPic)
    if sf then
        self.ui.m_sprFlag:setSpriteFrame(sf)
    end
    self.ui.m_lbDesc:setString(getLang(info.name))
    --多个rewardID
    if  table.isNilOrEmpty(info.rewardData) then
        info.rewardData = {}
        
        for i,v in ipairs(info.rewardIds) do
            local reward = GlobalData:call("getCachedRewardData", tostring(v))
            local rewardData = arrayToLuaTable(reward)
            if not table.isNilOrEmpty(rewardData) then
                for j,v in ipairs(rewardData) do
                    v.showParticle = i == 1
                    v.value.num =  v.value.num * 2
                    table.insert( info.rewardData,v)
                end
            end
        end
    end
    self.ui:setTableViewDataSource("m_listTableView", info.rewardData)
end





return DiamondFlopRewardCell
