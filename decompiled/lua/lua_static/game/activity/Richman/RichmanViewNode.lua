-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 主页面node

local RichmanViewNode = class("RichmanViewNode", cc.Layer)

function RichmanViewNode:ctor(ctl)
    self.ctl = ctl
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanViewNode.ccbi",0,nil,true,
    {"onClickRwd"})
end

function RichmanViewNode:refreshCell(info, idx)
    if not table.isNilOrEmpty(self.m_info) and self.m_idx ~= 1 and self.m_info.level ~= info.level then
        self:showAnim()
    end
    self.m_info = info
    self.m_idx = idx
    local bgName = 'Richman_Node' .. info.level .. '.png'
    if idx == 1 then
        bgName = 'Richman_NodeStart.png'
    end
    local picFrame = utils.getSafeSpriteFrame( bgName, "Richman_Node0.png" )
    if picFrame then
        self.ui.m_bg:setSpriteFrame(picFrame)
    end
end

function RichmanViewNode:setCountLabel(count)
    self.ui.m_countLabel:setVisible(true)
    self.ui.m_countLabel:setString("X"..count)
end

function RichmanViewNode:onClickRwd(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or self.m_idx == 1 then
        return
    end
    local rewardIds = self.m_info.rewardIds
    local rwdTbl = string.split(rewardIds, ';')
    local curLevel = atoi(self.m_info.level) + 1
    local maxLevel = #rwdTbl
    local rwdParam = {
        level = curLevel,
        curRwd = rwdTbl[curLevel],
        nextRwd = (curLevel<maxLevel and self.m_idx~=1) and rwdTbl[curLevel + 1] or nil,
    }
    local view = Drequire("game.activity.Richman.RichmanRewardView"):create(rwdParam)
    PopupViewController:addPopupView(view)
end

function RichmanViewNode:showAnim()
    if not self.animaObj then
	    self.animaObj = utils.createSpine( 'RichmanUpgrade_face' )
        self.ui.m_animNode:addChild(self.animaObj)
    end
    if self.animaObj then
        self.animaObj:setAnimation(0, "animation", false)
    end
end

return RichmanViewNode