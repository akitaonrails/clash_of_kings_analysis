local MagicBookSkillCell =
    class(
    "MagicBookSkillCell",
    function()
        return cc.Layer:create()
    end
)

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png" --huang
}

local MagicSkillIconGrayBgTag = {
    [1] = "skillIconBg_lv_1.png", --lv
    [2] = "skillIconBg_lan_1.png", --lan
    [3] = "skillIconBg_zi_1.png", --zi
    [4] = "skillIconBg_cheng_1.png", --cheng
    [5] = "skillIconBg_huang_1.png" --huang
}

local MagicBookSkillNodeTag = {
    Left = 0, -- 左
    Right = 1 -- 右
}
function MagicBookSkillCell:create(idx)
    local ret = MagicBookSkillCell.new()
    Drequire("game.magic.book.MagicBookSkillCell_ui"):create(ret)
    ret.m_idx = idx
    if ret:initView() then
        return ret
    end
end

function MagicBookSkillCell:initView()
    self.ui.node_left:setUseTouchScale(true)
    self.ui.node_right:setUseTouchScale(true)

    return true
end

function MagicBookSkillCell:refreshCell(info, idx)
    if nil == info then
        return
    end
    self.m_info = info.data
    self.m_parent = info.parent
    if #self.m_info == 1 then
        self.ui.node_right:setVisible(false)
    elseif #self.m_info == 2 then
        self.ui.node_right:setVisible(true)
        self.m_rightInfo = self.m_info[2]
        self.m_rightSkillId = self.m_rightInfo.skillBaseId
        self:resetStarState(MagicBookSkillNodeTag.Right)
        self:resetAwakeState(MagicBookSkillNodeTag.Right)
    else
        return
    end
    self.m_leftInfo = self.m_info[1]
    self.m_leftSkillId = self.m_leftInfo.skillBaseId
    self:resetStarState(MagicBookSkillNodeTag.Left)
    self:resetAwakeState(MagicBookSkillNodeTag.Left)

    -- self.ui.btn_left:setSwallowsTouches(false)
    -- self.ui.btn_right:setSwallowsTouches(false)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function MagicBookSkillCell:onLeftBtnClick()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_leftSkillId), "skillBaseId")
    CCSafeNotificationCenter:postNotification("magic.book.skillCellClicked", dict)
end

function MagicBookSkillCell:onRightBtnClick()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_rightSkillId), "skillBaseId")
    CCSafeNotificationCenter:postNotification("magic.book.skillCellClicked", dict)
end

function MagicBookSkillCell:onTouchBegan(x, y)
    if self.m_parent and not isTouchInside(self.m_parent, x, y) then
        return false
    end
    self.touchPoint = ccp(x, y)

    if isTouchInside(self.ui.btn_left, x, y) then
        self.touchType = 1
        self.ui.node_left:setTouchScaled(true)
        return true
    end

    if isTouchInside(self.ui.btn_right, x, y) then
        self.touchType = 2
        self.ui.node_right:setTouchScaled(true)
        return true
    end
    self.touchType = 0
    return true
end

function MagicBookSkillCell:onTouchEnded(x, y)
    self.ui.node_left:setTouchScaled(false)
    self.ui.node_right:setTouchScaled(false)
    if ccpDistance(self.touchPoint, ccp(x, y)) <= 10 then
        if self.touchType == 1 then
            self:onLeftBtnClick()
        elseif self.touchType == 2 then
            self:onRightBtnClick()
        end
    end
end

function MagicBookSkillCell:resetStarState(tempIndex)
    local tempNode = self.ui.node_left
    local tempInfo = self.m_leftInfo
    local tempSkillIconBg = self.ui.img_skillIconBg1
    if tempIndex == MagicBookSkillNodeTag.Right then
        tempNode = self.ui.node_right
        tempInfo = self.m_rightInfo
        tempSkillIconBg = self.ui.img_skillIconBg2
    end

    --name
    local nameLabel = tempNode:getChildByTag(0)
    local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", tempInfo.skillBaseId, "name")
    nameLabel:setString(getLang(nametxt))

    --star
    local starNode = tempNode:getChildByTag(1)
    local starTxt = tonumber(tempInfo.star)
    for i = 1, 5 do
        if starTxt >= i then
            starNode:getChildByTag(i):setVisible(true)
        else
            starNode:getChildByTag(i):setVisible(false)
        end
    end

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", tempInfo.skillBaseId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    local iconSprite = tempNode:getChildByTag(2)
    if frame then
        iconSprite:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:call("setSpriteGray", iconSprite, not tempInfo.isActived)

    --level
    local levelLabel = tempNode:getChildByTag(3)
    levelLabel:setString(tempInfo.level)

    --技能背景读取动态资源
    local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", tempInfo.skillBaseId, "color")
    local iconPicName = MagicSkillIconBgTag[tonumber(iconColor)]
    if not tempInfo.isActived then
        iconPicName = MagicSkillIconGrayBgTag[tonumber(iconColor)]
    end
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        tempSkillIconBg:setSpriteFrame(frame)
    end

    --粒子效果
    local nodeParticle = tempNode:getChildByTag(4)
    nodeParticle:removeChildByTag(1000)
    if tempInfo.isActived then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/"
        local particle = ParticleController:call("createParticleForLua", plistPath .. "modian_" .. tonumber(iconColor))
        if particle then
            particle:setContentSize(cc.size(1000, 1000))
            particle:setTag(1000)
            nodeParticle:addChild(particle)
        end
    end

    --红点提示
    local tipsSpr = tempNode:getChildByTag(5)
    dump(MagicManager.m_tipsSkillTbl[tostring(tempInfo.type)], "tempNode:getChildByTag(5)")
    if
        tempInfo.type and MagicManager.m_tipsSkillTbl[tostring(tempInfo.type)] and
            MagicManager.m_tipsSkillTbl[tostring(tempInfo.type)][tostring(tempInfo.skillBaseId)]
     then
        tipsSpr:setVisible(true)
    else
        tipsSpr:setVisible(false)
    end
end

function MagicBookSkillCell:resetAwakeState(tempIndex)
    local tempNode = self.ui.m_leftAwakeNode
    local tempInfo = self.m_leftInfo
    local tempAwakeBgSpr = self.ui.m_leftAwakeBgSpr
    local tempAwakeLvSpr = self.ui.m_leftAwakeLvSpr
    if tempIndex == MagicBookSkillNodeTag.Right then
        tempNode = self.ui.m_rightAwakeNode
        tempInfo = self.m_rightInfo
        tempAwakeBgSpr = self.ui.m_rightAwakeBgSpr
        tempAwakeLvSpr = self.ui.m_rightAwakeLvSpr
    end
    MagicManager.setAwakeLv(tempNode, tempAwakeBgSpr, tempAwakeLvSpr, tempInfo.awaken, 0.8, true)
end

return MagicBookSkillCell
