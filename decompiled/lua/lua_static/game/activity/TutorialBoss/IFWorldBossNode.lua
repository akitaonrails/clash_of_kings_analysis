-- @Author: yanwei
-- @Date: 2022-08-22 16:37:33
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-22 16:37:33
-- 世界boss 支持城堡皮肤
local IFWorldBossNode = class('IFWorldBossNode', cc.Node)

function IFWorldBossNode:create(dicData)
    local node = IFWorldBossNode.new()
    if node:initView(dicData) then
        return node
    end
end

function IFWorldBossNode:initView(dicData)
    self.m_dict = dicData
    registerNodeEventHandler(self)
    return true
end

function IFWorldBossNode:onEnter()
    -- avatar 设计模式决定在这里刷新
    self:updateView()
end

function IFWorldBossNode:updateView()
    local dicData = self.m_dict
    local bossId = dicData:objectForKey('bossId')
    self.m_bossId = tolua.cast(bossId, 'CCString'):getCString()
    local state = dicData:objectForKey('state')
    self.m_state = tolua.cast(state, 'CCInteger'):getValue()
    local isRepeat = dicData:objectForKey('repeat')
    self.m_isRepeat = tolua.cast(isRepeat, 'CCBool'):getValue()
    local loopCnt = dicData:objectForKey('loopCnt')
    self.m_loopCnt = tolua.cast(loopCnt, 'CCInteger'):getValue()
    local callFunc = dicData:objectForKey('callFunc')
    self.m_callFunc = tolua.cast(callFunc, 'cc.CallFunc')
    local skinconfig = CCCommonUtilsForLua:getPropByIdGroup('worldboss', self.m_bossId, 'skinconfig')
    self.m_isRenma = false

    self.m_spine = nil
    local _,ext = self:getaAniName()
    skinconfig = skinconfig..ext
    self.m_skinconfig = skinconfig
    local skinFile = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"..skinconfig..'.config'
    if not cc.FileUtils:getInstance():isFileExist(skinFile)  then
        -- 默认
        self.m_isRenma = true

    end
    self.m_currentNum = 0
    if self.m_isRenma then
        local ani = self:getDefaultAnimation()
        self:addChild(ani)
        self.m_spine = ani
        local name = self:getaAniName()
        self.m_spine:setAnimation(0, name, true)
        --下载
        ani = self:getSkinAnimation()
        ani:downloadAvatar(true)
    else
        local ani = self:getSkinAnimation()
        self:addChild(ani)
        self.m_spine = ani:getAnimationObj()
    end
    if self.m_callFunc then
        self.m_spine:registerSpineEventHandler(function(event) self:spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function IFWorldBossNode:spineEventComplete(evt)
    -- body
    self.m_currentNum = self.m_currentNum+1
    if self.m_currentNum>=self.m_loopCnt then
        self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        if self.m_callFunc then
            self.m_callFunc:execute()
        end
    end
end

function IFWorldBossNode:getDefaultAnimation()
    local skinname = "Spine/World/rm.json";
    local atlasname = "World/World_3.atlas";
    local spine = IFSkeletonAnimation:call("create", skinname, atlasname)
    return spine
end

function IFWorldBossNode:getSkinAnimation()
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(self.m_skinconfig)
    return avatarShow
end

function IFWorldBossNode:getaAniName()
    local aniName = ''
    local skin_ext = ''
    if self.m_state == BatchTagType.WorldBossDJ then
        aniName = "dj"

    elseif self.m_state == BatchTagType.WorldBossGJ then
        aniName = "gj"
        skin_ext = '_gongji'
    elseif self.m_state == BatchTagType.WorldBossSW then
        aniName = "sw"
        skin_ext = '_siwang1'
    elseif self.m_state == BatchTagType.WorldBossOver then
        aniName = "sw2";
        if self.m_isRenma then
            aniName = "sw"
        end
        skin_ext = '_siwang2'
    elseif self.m_state == BatchTagType.WorldBossBone then
        if isFunOpenByKey("new_worldboss_617") then
            aniName = "sw"
        else
            aniName = "sw3"
        end
        skin_ext = '_iwang3'
    elseif self.m_state == BatchTagType.WorldBossToBone then
        aniName = "sw4";
        skin_ext = '_siwang4'
    end
    return aniName, skin_ext
end

function AddWorldBossNode(dict)
    local parent = dict:objectForKey('parent')
    parent = tolua.cast(parent, "cc.Node")
    parent:removeAllChildren()
    local node = IFWorldBossNode:create(dict)
    if node then
        parent:addChild(node)
    end
end

return IFWorldBossNode