local SBFSoundIcon = class("SBFSoundIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(255,255,255)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local ccud = cc.UserDefault:getInstance()
function SBFSoundIcon.create(nodeSize, contentSize)
    local view = SBFSoundIcon.new(nodeSize) 
    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function SBFSoundIcon:initView(nodeSize, contentSize)  
    
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")	
    
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    local sound =  ccud:getBoolForKey("isBGMusicOn",true)

    local icon = sound and  "music.png" or   "musicoff.png"
    self.m_icon = getSafeSprite(icon, "music.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.6)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont(getLang("105242"), "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(ccWhite)
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(self.m_label)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function SBFSoundIcon:onEnter()
    registerScriptObserver(self, self.soundUpdateView, "skySoundUpdate")
end

function SBFSoundIcon:onExit()
    unregisterScriptObserver(self, "skySoundUpdate")
end

function SBFSoundIcon:soundUpdateView()
    local sound =  ccud:getBoolForKey("isBGMusicOn",true) 
    local icon = sound and  "music.png" or "musicoff.png"
    local sf = utils.getSafeSpriteFrame(icon,icon)
    self.m_icon:setSpriteFrame(sf)
end


function SBFSoundIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function SBFSoundIcon:updateView()
    if self.sceneId == SCENE_ID_WORLD then
       -- local left = math.max(0, sbfCtrl.generalAwakeChallengeMaxNum - sbfCtrl.generalAwakeChallengeNum)
       -- self.m_label:setString(string.format("%d/%d", left, sbfCtrl.generalAwakeChallengeMaxNum))
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function SBFSoundIcon:soundClose()
    SoundController:call("sharedSound"):call("stopAllMusic")
    LuaController:flyHint("", "", getLang("101345"))
    local pf = cc.Application:getInstance():getTargetPlatform()
    if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
        CCCommonUtilsForLua:call("callChatServericeFunByID", 1)
    end    
end 

function SBFSoundIcon:soundOpen()
        local bgMusicName = SoundController:call("sharedSound"):call("getBG_NAME")
        bgMusicName = tostring(bgMusicName)
        local pf = cc.Application:getInstance():getTargetPlatform()
        if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
            SoundController:call("sharedSound"):call("loadMusicByName", bgMusicName)
        end
        SoundController:call("sharedSound"):call("playBGMusic", bgMusicName)
        LuaController:flyHint("", "", getLang("101348"))
end 

function SBFSoundIcon:touchEvent()
    --LogController:postEventLog("HeroAwake", {tag = "LeftIconToHeroChallenge",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
  --  sbfCtrl:openMainView()
  local sound =  ccud:getBoolForKey("isBGMusicOn",true)
  sound = not sound

  local icon = sound and  "music.png" or "musicoff.png"
  local sf = utils.getSafeSpriteFrame(icon,icon)
  self.m_icon:setSpriteFrame(sf)
  ccud:setBoolForKey("isBGMusicOn",sound)

  if sound then 
    self:soundOpen()
  else 
    self:soundClose()
  end 
  ccud:flush()
end

return SBFSoundIcon
