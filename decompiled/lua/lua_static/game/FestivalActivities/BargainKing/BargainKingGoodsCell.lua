--[[
Author: zhaibin
Date: 2021-09-06 10:34:10
LastEditTime: 2021-09-06 10:36:11
LastEditors: zhaibin
Description: 
--]]
local BargainKingGoodsCell = class("BargainKingGoodsCell", cc.TableViewCell)
function BargainKingGoodsCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"BargainKingGoodsCell.ccbi",0,nil,true,{"onBtnAdd", "onBtnDel"})
    self:initCell()
end

function BargainKingGoodsCell:initCell()
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
end


function BargainKingGoodsCell:refreshCell(nId, idx)
    self.m_nIdx = idx
    self.m_id = nId
    self.ui.m_pBtnDel:setVisible(nId ~= "")
    self.ui.m_pBtnAdd:setVisible(nId == "")
    self.ui.m_goodsNode:removeAllChildren()
    self.ui.m_numNode:setVisible(false)
    if self.m_id and self.m_id ~= "" then        
        self:setBoxReward()
    end    
end

function BargainKingGoodsCell:setBoxReward()
    self.ui.m_goodsNode:removeAllChildren()
    local info = self.m_control:getBargainKingInfo()
    local allGoods = {}
    local rewardId = ""
    if info then
        allGoods = info.allGoods or {}
    end

    for k, var in pairs(allGoods) do
        if var.id == self.m_id then
            rewardId = var.rewardId
            break 
        end
    end

    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",rewardId)
    else
        local rewardArr = arrayToLuaTable(reward)
        if #rewardArr > 0 then
            local rewardData = rewardArr[1]
            self.ui.m_goodsNode:removeAllChildren()
            self.ui.m_numNode:setVisible(true)
            LibaoCommonFunc.createDataItemTouchNode({
                itemData = {
                    type = 0,
                    itemId = rewardData.value.id,
                    num = atoi(rewardData.value.num)
                },
                iconNode = self.ui.m_goodsNode,
                iconSize = 85,
                numLabel = nil,                                
            })
            local str = CC_ITOA_K(atoi(rewardData.value.num))
            self.ui.m_lblNum:setString("X" .. str)
            self.ui.m_goodsNode:removeChildByTag(GOODS_BG_TAG)
        end
    end
end

function BargainKingGoodsCell:onCleanup()

end

-- 删除 道具
function BargainKingGoodsCell:onBtnDel()
    self.m_control:deleteTempGoodByIndex(self.m_nIdx + 1)
end

-- 添加道具
function BargainKingGoodsCell:onBtnAdd()  
    local param = {}
    param.nBoxIdx = self.m_nIdx + 1
    local view = Drequire("game.FestivalActivities.BargainKing.BargainKingSelectView"):create(param)
    PopupViewController:addPopupView(view)
end


return BargainKingGoodsCell
