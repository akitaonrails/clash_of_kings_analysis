--对战棋 对战棋子

local GameChessPiece = class("GameChessPiece", function()
    return CCTableViewCell:new() 
end)

function GameChessPiece:create(info)
    local view = GameChessPiece.new(info)
    Drequire("game.GameChess.GameChessPiece_ui"):create(view, 0)
    view:initCell(info)
    return view
end
function GameChessPiece:initCell()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self:setAnchorPoint(0.5,0.5)
    -- body
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
end

function GameChessPiece:refreshCell(info)
    self.pieceInfo = info
    self.pieceXMLInfo = self.ctrl.chessPieceXml[ info.chessType]
    --棋子图片
    local sf = CCLoadSprite:call("getSF",  self.pieceXMLInfo.icon..".png")
    self.ui.m_sprPiece:setSpriteFrame(sf)
    self.ui.m_effectSpr:setVisible(false)
    --背景皮肤
    local skinData =  self.ctrl.skinData[info.skinId] or {}
    local bgPic = skinData.chessBg or "chessBg0"
    local sf = CCLoadSprite:call("getSF", bgPic .. ".png")
    self.ui.m_sprBg:setSpriteFrame(sf)

    self.ui.m_progress:setPercentage(100)
    --当前血量 攻击力
    self.curAttack = info.maxAttack
    self.curBlood = info.maxHp
end
function GameChessPiece:setProgressVisible(isVisible)
    self.ui.m_progress:setVisible(isVisible)
end
--攻击动作 
function GameChessPiece:playAttackAct(actionInfo,endCallBack)
    self.ui.m_sprPiece:setVisible(false)
    --技能icon
    local skillId = actionInfo.skillId or "0"
    local skillXml = self.ctrl.chessSkillXml[actionInfo.skillId]

    local icon = skillXml and skillXml.icon..".png" or "s0.png"
    local sf = CCLoadSprite:call("getSF",  icon)
    if sf then
        self.ui.m_effectSpr:setSpriteFrame(sf)
    end
    self.ui.m_effectSpr:setVisible(true)
    --放大动作
    local action1 = cc.ScaleTo:create(0.2,1.2)
    local action2 = cc.ScaleTo:create(0.1,1)
    local callFunc = cc.CallFunc:create(function()
        self.ui.m_effectSpr:setVisible(false)
        self.ui.m_sprPiece:setVisible(true)
        if endCallBack then
            endCallBack()
        end
    end)
    self:stopAllActions()
    self:runAction(cc.Sequence:create(action1,action2,callFunc))
     
end
--被攻击动作 effectType 0 加血 1 加攻击 2 用闪避 反弹
function GameChessPiece:playBeAttackedAct( actionInfo, endCallBack)
    self:stopAllActions()
    self:playBloodAct(actionInfo)
  
    if actionInfo.effectType == 0 then
        --加血
        self:playSkillEffect(actionInfo)
        return
    elseif actionInfo.effectType == 1 then
        --加攻击
        self:addAttackAct()
        return
    elseif actionInfo.effectType == 5    then
        --被动技能生效 使用闪避技能
        actionInfo.skillId = self.pieceInfo.skillId 
        self:playAttackAct(actionInfo)
        return
    elseif  actionInfo.effectType == 3 and self.pieceInfo.skillId == "52235197" then
        --反弹
        actionInfo.skillId = self.pieceInfo.skillId
        self:playHurtAction(actionInfo,function()
            self:playSkillEffect(actionInfo)
        end)
        return
    elseif actionInfo.effectType == 6 then
        --反弹伤害 效果和普通伤害一样
        actionInfo.skillId = "0"
    end
    if  actionInfo.skillId  and actionInfo.skillId ~= "0" then
        self:playSkillEffect(actionInfo,function()
            self:playHurtAction(actionInfo)
        end)
    else
        self:playHurtAction(actionInfo)
    end
   
end

function GameChessPiece:isDead()
   return self.curBlood == 0
end
-- 血条动作 加血 减血
function GameChessPiece:playBloodAct(actionInfo)
    if actionInfo.value == 0 then
        return
    end
    local value = 0 -  actionInfo.value
    if actionInfo.effectType == 0 then
        --加血
        value = actionInfo.value
    end
    
    local curBlood  = math.max(actionInfo.oldVal + value,0)
    self.curBlood = curBlood
  
    local pro = curBlood/self.pieceInfo.maxHp *100
    --进度条动作
    local alltime = 1
    local time = alltime * (actionInfo.value/self.pieceInfo.maxHp) 
    local delayTime = cc.DelayTime:create(0.2)
    local progressTo = cc.ProgressTo:create(time,pro)
    local easeOut = tolua.cast(cc.EaseOut:create(progressTo, 1.5), "cc.ActionEase")
    self.ui.m_progress:stopAllActions()
    self.ui.m_progress:runAction(cc.Sequence:create(delayTime,easeOut));  
    local num = value > 0 and "+"..value or value
   -- self.ui.m_lbHurt:setString( num)
end
--受伤效果
function GameChessPiece:playHurtAction(actionInfo,endcallBack)
    if actionInfo.value == 0 then
        return
    end
    local skillId = actionInfo.skillId or "0"
    local skillXml = self.ctrl.chessSkillXml[skillId]
   
    local time = 0
    if  skillXml.hurtIcon and  skillXml.hurtIcon ~= "" then
        self.ui.m_effectSpr:setVisible(true)
        local sf = CCLoadSprite:call("getSF",  skillXml.hurtIcon..".png")
        self.ui.m_effectSpr:setSpriteFrame(sf)
        self.ui.m_lbHurt:setVisible(true)
        self.ui.m_lbHurt:setString( 0 -  actionInfo.value)
        time = 0.35
    end
    local delayTime = cc.DelayTime:create(time)
    local callFunc = cc.CallFunc:create(function()
        self.ui.m_lbHurt:setVisible(false)
        self.ui.m_effectSpr:setVisible(false)
       
        if self:isDead() then
            --死亡后处理
            self.ui.m_effectSpr:setVisible(true)
            local sf = CCLoadSprite:call("getSF",  "s100.png")
            self.ui.m_effectSpr:setSpriteFrame(sf)
            self.curAttack = 0
            return
        end
        if endcallBack then
            endcallBack ()
        end
    end)
   
    self.ui.m_effectSpr:stopAllActions()
    self.ui.m_effectSpr:runAction(cc.Sequence:create(delayTime,callFunc))
end
--被技能伤害效果
function GameChessPiece:playSkillEffect(actionInfo,endcallBack)
    local skillId = actionInfo.skillId or "0"
    local skillXml = self.ctrl.chessSkillXml[skillId]
    local time = 0
    if  skillXml.effect and skillXml.effect ~= "" and not skillXml.flyFlag then
        local effect = skillXml.effect..".png"
        local sf = CCLoadSprite:call("getSF",  effect)
        if sf then
            self.ui.m_effectSpr:setSpriteFrame(sf)
        end
        self.ui.m_effectSpr:setVisible(true)
        time = 0.2
    else
        self.ui.m_effectSpr:setVisible(false)
    end
    --  self.ui.m_effectSpr:setOpacity(0)
    -- local fadeIn = cc.FadeIn:create(0.2)
   
    local delayTime = cc.DelayTime:create(time)
    local callFunc = cc.CallFunc:create(function()
        self.ui.m_effectSpr:setVisible(false)
        if endcallBack then
            endcallBack ()
        end
    end)
    self.ui.m_effectSpr:stopAllActions()
    self.ui.m_effectSpr:runAction(cc.Sequence:create(delayTime,callFunc))
end

--加攻击
function GameChessPiece:addAttackAct(actionInfo)
    if actionInfo.value == 0 then
        return
    end
    local value =  tonumber(actionInfo.value)
    self.curAttack =  tonumber(self.pieceInfo.maxAttack) + value

end




function GameChessPiece:onEnter()
    
end

function GameChessPiece:onExit()
    
end


return GameChessPiece
