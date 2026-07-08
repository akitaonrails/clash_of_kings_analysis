-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 cell

local FormationBuyCell = class("FormationBuyCell", cc.TableViewCell)

function FormationBuyCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FormationBuyCell.ccbi",0,nil,true,
    {'onClickReward'})
    self:initCell()
end

function FormationBuyCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

function FormationBuyCell:initCell()

end

function FormationBuyCell:refreshCell( info, idx )
    self.m_data = info
    local rwdData = self:getMgrIns():getRewards(info.rewardId)
    -- 52045004=累计获得个人积分{0}
    self.ui.m_pLabelDes:setString(getLang('52045004', info.stageGrade))
    -- 102173={0}/{1}
    self.ui.m_pLabelProcess:setString(getLang('102173', info.nowGrade, info.stageGrade))
    local canGet = atoi(info.nowGrade) >= atoi(info.stageGrade)
    self.ui.m_getBtn:setEnabled(canGet and info.isReceive == '0')
    local btnStr = info.isReceive == '0' and '138029' or '140238'
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang(btnStr))

    --奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local listData = clone(rwdData.data)
    local keyData = {
        type = RewardTypeConfig.R_GOODS,
        value = {
            id = self:getMgrIns():getKeyItemId(),
            num = '1',
            rate = '100'
        }
    }
    table.insert(listData, 1, keyData)
    local n1 = utils.getMultiRewardNode(listData,{420,"icon_kuang.png",
            70,100,1,{cc.c3b(255, 255, 255),18} , 6})
    self.ui.m_iconNode:addChild(n1)
end

function FormationBuyCell:onClickReward()
    self.ui.m_getBtn:setEnabled(false)
    self:getMgrIns():reqStageGradeReward(self.m_data.stageGrade)
end

return FormationBuyCell