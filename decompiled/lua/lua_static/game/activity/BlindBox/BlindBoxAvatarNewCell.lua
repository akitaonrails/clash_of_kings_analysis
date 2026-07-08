
--盲盒活动外显cell
local BlindBoxAvatarNewCell = class("BlindBoxAvatarNewCell", function()
    return CCTableViewCell:new() 
end)
function BlindBoxAvatarNewCell:initCell()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    self:setAnchorPoint(0,0)
end
function BlindBoxAvatarNewCell:create(ccbi)
    local view = BlindBoxAvatarNewCell.new()
    Drequire("game.activity.BlindBox.BlindBoxAvatarCell_ui"):create(view, 0)
    view:initCell()
    return view
end


function BlindBoxAvatarNewCell:refreshCell( info )
    self.rewardId = info.rewardId
    self.info = info
    self.ui.m_sprDi:setVisible(info.isCard)
    self.isCard = info.isCard
    self.isPic =  info.isPic 
    local reward = GlobalData:call("getCachedRewardData", tostring(info.rewardId))
    local rewardData = arrayToLuaTable(reward)
    if not table.isNilOrEmpty(rewardData) then
        local reward = rewardData[1]
        self:refreshItem(reward.value.id)
        
    end
    --是否已获得
    if info.isGet ~= nil then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprAvatar,  not info.isGet)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprLiang,  not info.isGet)
    end
    self:refreshVotes(info)
    
end
function BlindBoxAvatarNewCell:refreshItem(itemId)
    ---外显图片
    self.itemId = itemId
    if self.isPic then
        self.ctrl:setCellUI({uiName = self.ui.m_labelName,uiPic = self.ui.m_sprAvatar},itemId)
    else
        self.ctrl:setCellUI({uiName = self.ui.m_labelName,uiSpine = self.ui.m_nodeAvatar},itemId)
    end
    --隐藏款
    local isSpecial = self.ctrl:isSpecial(itemId)
    self.ui.m_nodeSpecial:setVisible(isSpecial)
    local scale = self:getScale()
   
    self.ui.m_sprLiang:setVisible(isSpecial)
    self.ui.m_lbEffect:setVisible(isSpecial and not self.isCard)
    if isSpecial and not self.isCard then
        local buffContent = self.ctrl:getAvatarBuffContent(itemId)
        self.ui.m_lbEffect:setString(buffContent)
    end
end
function BlindBoxAvatarNewCell:refreshVotes(info)
    --是否显示 竞猜
    self.ui.m_nodeGuess:setVisible(info.votes ~= nil)
    if info.votes then
        self.ui.m_lbVotes:setVisible(info.votes > 0)
        self.ui.m_lbVotes:setString(getLang("9461759"))
        self.ui.m_btnGuess:setVisible(info.votes == -1)
        self.ui.m_btnGuess:setEnabled(info.guessEndTime > getTimeStamp())
    end
end

function BlindBoxAvatarNewCell:showAnim(size,index)
    self.ui.m_nodeAvatar:setVisible(false)
    self.ui.m_lbEffect:setVisible(false)
    self.ui.m_labelName:setVisible(false)
    self.ui.m_nodeAvatar:stopAllActions()
    local targetScale = size == 1 and 1.3 or 1
    self.ui.m_nodeAvatar:runAction(cc.Sequence:create(
        cc.ScaleTo:create(0.01, targetScale + 3),
		cc.DelayTime:create(0.2 * index),
        cc.Spawn:create(cc.Show:create(), cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, targetScale))),
        cc.CallFunc:create(function()
            if size == 1 then
                local offset = 30
                self.ui.m_lbEffect:setPositionY(self.ui.m_lbEffect:getPositionY() - offset)
                self.ui.m_labelName:setPositionY(self.ui.m_labelName:getPositionY() - offset)
            end
            self.ui.m_lbEffect:setVisible(true)
            self.ui.m_labelName:setVisible(true)
        end)
    ))
    
end

function BlindBoxAvatarNewCell:onEnter()
    
end

function BlindBoxAvatarNewCell:onExit()
   
end
--点击竞猜
function BlindBoxAvatarNewCell:onClickBtnGuess()
     self.ui.m_btnGuess:setEnabled(false)
     if self.info.guessCallBack then
        self.info.guessCallBack()
     end
    
end


return BlindBoxAvatarNewCell
