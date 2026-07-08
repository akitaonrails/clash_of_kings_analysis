local AnswerQuestionRaceAni =
    class(
    "AnswerQuestionRaceAni",
    function()
        return cc.Node:create()
    end
)

function AnswerQuestionRaceAni:create()
    local view = AnswerQuestionRaceAni.new()
    if view:initView() then
        return view
    end
end

function AnswerQuestionRaceAni:ctor()
    self.PersonAniInterval = 1.0
end

function AnswerQuestionRaceAni:initView()
    local ani = "answer_question_choice_ani_face_idle"
    self.aniObj = Drequire("game.avatar.AvatarFaceShowView").new(ani)
    self:addChild(self.aniObj)
    self.aniObj:setZOrder(10)

    self:setIdle()
    self:setSide(1)
    self:setGlow(false)

    return true
end

function AnswerQuestionRaceAni:setGlow(glow)
    if glow then
        if not self.glowObj then
            local glowAni = "answer_question_choice_ani_face_select_glow"
            self.glowObj = Drequire("game.avatar.AvatarFaceShowView").new(glowAni)
            self:addChild(self.glowObj)
            self.glowObj:setZOrder(1)
        end
    end
    if self.glowObj then
        self.glowObj:setVisible(glow)
    end
end

function AnswerQuestionRaceAni:setIdle()
    if self.aniObj.animationObj then
        self.aniObj.animationObj:setAnimation(0, "idle", true)
    end
end

function AnswerQuestionRaceAni:setMove()
    if self.aniObj.animationObj then
        self.aniObj.animationObj:setAnimation(0, "move", true)
    end
end

function AnswerQuestionRaceAni:setSide(side)
    if side == 1 then
        self:setScaleX(1)
    else
        self:setScaleX(-1)
    end
end

function AnswerQuestionRaceAni:moveToPos(to, from)
    if from then
        self:setPosition(from)
    else
        from = self:getPostion()
    end

    if to.x >= from.x then
        self:setSide(1)
    else
        self:setSide(-1)
    end

    self:setMove()
    local moveAction = cc.MoveTo:create(self.PersonAniInterval, to)
    local callfunc =
        cc.CallFunc:create(
        function()
            self:setIdle()
        end
    )
    local sequence = cc.Sequence:create(moveAction, callfunc)
    self:runAction(sequence)
end

return AnswerQuestionRaceAni
