-- @Author: yanwei
-- @Date: 2020-12-18 16:51:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-18 16:51:39
-- 当列表为空时的跳转cell
local FTNewJumpCell = class('FTNewJumpCell', cc.Node)

function FTNewJumpCell:create()
    local node = FTNewJumpCell.new()
    CCBLoadFile('FTNewJumpCell', node)
    node:initView()
    return node
end

function FTNewJumpCell:initView()
    CCCommonUtilsForLua:setButtonTitle(self.m_btn1, getLang("106228"))--106228=前往
    CCCommonUtilsForLua:setButtonTitle(self.m_btn2, getLang("106228"))--106228=前往
    --52034849=跳转阵法演练
    --52034850=跳转白金拍卖行
    self.m_lblDesc1:setString(getLang('52034849'))
    self.m_lblDesc2:setString(getLang('52034850'))
end

function FTNewJumpCell:onClickJump(pSender)
    -- 按钮
    local tag = pSender:getTag()
    PopupViewController:call("removeAllPopupView")
    local control = require('game.formationTrain.FormationTrainCtr'):getInstance()
    if tag == 1 then
        control:jumpView('luck')
    else
        local view = Drequire('game.formationTrain.auction.FTAuctionView'):create()
        PopupViewController:addPopupInView(view)
    end
end

return FTNewJumpCell