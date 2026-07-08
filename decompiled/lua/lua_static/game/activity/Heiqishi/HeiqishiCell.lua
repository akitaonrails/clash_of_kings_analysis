--黑骑士 奖励cell
local  HeiqishiCtl = require("game.activity.Heiqishi.HeiqishiCtl").getInstance()
local HeiqishiCell = class('HeiqishiCell', cc.TableViewCell)

function HeiqishiCell:create()
    local cell = HeiqishiCell.new()
    Drequire("game.activity.Heiqishi.HeiqishiCell_ui"):create(cell, 0)
    return cell
end
function HeiqishiCell:refreshCell(info, idx)
    local aActivityInfo = HeiqishiCtl.aActivityInfo
   
    local icon = aActivityInfo.curPosIdx == idx and "Heiqishi_list1" or "Heiqishi_list2" 
     self.ui.m_sprBg:setSpriteFrame(CCLoadSprite:call("getSF",icon .. ".png"))
     self.ui.m_lbScore:setString(getLang("10300010",info.member_kill))
     self.ui.m_lbScoreA:setString(getLang("10300011",info.alliance_kill))
     self.ui.m_lb1:setString(info.index)
     local isBoxVisible = false
     local rewards =arrayToLuaTable(GlobalData:call("getCachedRewardData", info.reward)) 
     if  table.isNilOrEmpty(rewards) then
         return
     end
     self.rewardId = info.reward
     self.rewards = rewards
     if info.honor then
        table.insert( self.rewards, 1, {
            pic = "Contribution_icon.png",
            num = tonumber(info.honor),
            name = getLang("115810"),
            desc = getLang("115810"),
        })
     end
    
    isBoxVisible = #rewards > 1
    self.ui.m_boxClose:setVisible(isBoxVisible)
    if isBoxVisible == false then
        LibaoCommonFunc.createItemInfoShow(rewards[1],self.ui.m_iconSpNode, 40, nil, nil)
    end
end
function HeiqishiCell:onClickBoxBtn()
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = self.rewardId, 
        reward= self.rewards,
    })
    PopupViewController:call("addPopupView", view)
end

function HeiqishiCell:HeiqishiCell()
    -- 选择奖励
    local view = Drequire('game.SeaTrade.SeaTradeReward'):create(self.info,self.index)
    PopupViewController:addPopupView(view)
end
-- 派遣|领奖
function HeiqishiCell:onClickBtn()
 
end

function HeiqishiCell:onEnter()
    
end

function HeiqishiCell:onExit()
  
end

return HeiqishiCell