
-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")


local touchPoint={}
local HeroTalentCell = class("HeroTalentCell", function()
        return cc.Layer:create() 
    end
)
HeroTalentCell.__index = HeroTalentCell

function HeroTalentCell:create(skillId,heroId,canUseTable,skillTab,aniContainer,nowGroup, params)
    local hero = HeroTalentCell.new()

    if hero:initNode(skillId,heroId,canUseTable,skillTab,aniContainer,nowGroup,params) == false then
        return nil
    end
    return hero
end

function HeroTalentCell:initNode(skillId,heroId,canUseTable,skillTab,aniContainer,nowGroup, params)

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 4, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/HeroTalentCellLua_v2.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("HeroTalentCell loadccb error")
        return false
    end
    self.nodeccb = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())
  
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.nodeccb:registerScriptHandler(onNodeEvent)

    self.m_heroId = heroId
    self.m_canUseTable = canUseTable
    self.m_skillId = skillId
    self.m_skillTab = skillTab
    self.m_aniContainer = aniContainer
    self.m_nowGroup = nowGroup
    self.m_isInherit = false

    -- params = {touchCellFunc = ***, talent == ***}
    self.m_params = params or {}
    self:getSkillInfo()
    return true

end

function HeroTalentCell:onEnter()
    local function onRefresh( ref )
        self:refreshData()
    end
    
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
    registerScriptObserver(self, self.getSkillInfo, "MsgHeroSkillInherit")
end

function HeroTalentCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
    unregisterScriptObserver(self, "MsgHeroSkillInherit")
end

-- 有传承技能时用新的技能ID显示技能信息，否则用原技能信息
function HeroTalentCell:getSkillInfo()
    local newSkillId = HeroManager.getInheritSkillId(self.m_heroId, self.m_skillId) 
    self.m_isInherit = newSkillId ~= self.m_skillId
    self.skillInfo = {
        icon = CCCommonUtilsForLua:getPropById(newSkillId,"icon"),
        type = CCCommonUtilsForLua:getPropById(newSkillId,"type"),
        frame = CCCommonUtilsForLua:getPropById(newSkillId,"frame"),
    }
    self:initLogic()
end

function HeroTalentCell:refreshData()
    
    local talent = self.m_params.talent or HeroManager.getHeroTalentInfo(self.m_heroId)
    
    --nowLevel
    local nowLevel = 0
    if nil ~= talent[self.m_skillId] then
        nowLevel = talent[self.m_skillId]
    end
    --maxLevel
    local maxLevel = CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")
    self.m_lvLabel:setString(nowLevel.."/"..maxLevel)

end

function HeroTalentCell:initLogic()
    
    local talent = self.m_params.talent or HeroManager.getHeroTalentInfo(self.m_heroId)

    self.m_picNode:removeAllChildren()

    if not string.isNilOrEmpty(self.skillInfo.frame) then
        local frame = self.skillInfo.frame ..".png"
        local frameSpr = CCLoadSprite:createSprite(frame)
         self.m_picNode:addChild(frameSpr)
        

        local isGray  =  false  
    
        if nil == self.m_canUseTable[tostring(self.m_skillId)] 
        or not HeroManager.isTalentSatisfiedAwakenLevel(self.m_skillId, self.m_heroId) then
            isGray = true  
        end 

        CCCommonUtilsForLua:call("setSpriteGray",frameSpr, isGray)       
    end
    
    --icon
    local icon = self.skillInfo.icon ..".png"
    local iconSpr = CCLoadSprite:createSprite(icon,13)
    iconSpr:setScale(85/iconSpr:getContentSize().width)
    self.m_picNode:addChild(iconSpr)

    --nowLevel
    local nowLevel = 0
    if talent ~= nil and nil ~= talent[self.m_skillId] then
        nowLevel = talent[self.m_skillId]
    end
    --maxLevel
    local maxLevel = CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")
    self.m_lvLabel:setString(nowLevel.."/"..maxLevel)

    --icon
    if tonumber(self.m_skillTab) == 1 then
        self.m_iconColorSprite:setColor(cc.c3b(255,0,0))
    elseif tonumber(self.m_skillTab) == 2 then
        --local spr = CCLoadSprite:createSprite("UI_Skill_icon_frame_blue.png")
        --self.m_skillItemBg:setVisible(false)
        -- spr:setPositionY(8)
        -- self.m_picNode:addChild(spr,-999)
        self.m_iconColorSprite:setColor(cc.c3b(0,155,255))
        -- if self.m_canUse == false then
        --     CCCommonUtilsForLua:setSpriteGray(spr, true);
        -- end
    elseif tonumber(self.m_skillTab) == 3 then
        --local spr = CCLoadSprite:createSprite("UI_Skill_icon_frame_green.png")
        --spr:setPositionY(8)
        --self.m_skillItemBg:setVisible(false)
        --self.m_picNode:addChild(spr,-999)
        self.m_iconColorSprite:setColor(cc.c3b(0,255,0))
        -- if self.m_canUse == false then
        --     CCCommonUtilsForLua:setSpriteGray(spr, true);
        -- end
    end
    
    self.m_canUse = true
    if nil == self.m_canUseTable[tostring(self.m_skillId)] 
    or not HeroManager.isTalentSatisfiedAwakenLevel(self.m_skillId, self.m_heroId) then --and talent[self.m_skillId] ~= tonumber(CCCommonUtilsForLua:getPropById(skillId,"max_lv")) then
        self.m_canUse = false
        CCCommonUtilsForLua:setSpriteGray(iconSpr, true);
        --CCCommonUtilsForLua:setSpriteGray(self.m_skillItemBg, true);
        self.m_iconColorSprite:setColor(cc.c3b(255,255,255))
    end
   
    if self.m_isInherit then
        -- 传承后用新动画
        self.m_particleNode:removeAllChildren()
        --plist
       
        
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath .. "sk_KnightActSelect.atlas" 
        local skin_json = rootPath .. "sk_KnightActSelect.json"
         
        if  not  self.m_canUse then 
            skin_file = rootPath .. "sk_KnightActSelect1.atlas" 
            skin_json = rootPath .. "sk_KnightActSelect1.json"
        else
             local params = {}
            params.parNode = self.m_particleNode    
            params.tblParticles = {"knight_kaohelizi.plist"}
            params.tblPositions = {ccp(0,0)}   
            createParticlesNode(params)
        end 

        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if cktx then
                cktx:setToSetupPose()
                cktx:setAnimation(0, "animation", true)            
                self.m_particleNode:addChild(cktx)
            end
        end
    else
        --particle
        if tonumber(self.skillInfo.type) ~= 0 then
            local particle = "particle/SkillIconGlowR_"
            if self.m_canUse then        
                if tonumber(self.m_skillTab) == 2 then
                    particle = "particle/SkillIconGlowB_"
                elseif tonumber(self.m_skillTab) == 3 then
                    particle = "particle/SkillIconGlowG_"
                end
            else
                particle = "particle/SkillIconGlowW_"
            end
            self.m_particleNode:removeAllChildren()
            for i=1,4 do
                if nil~= self.m_particleNode then             
                    local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", particle..i)
                if nil ~= particle1 then
                    self.m_particleNode:addChild(particle1)
                    particle1:setPosition(CCPoint(0, 0))
                    end
                end
            end
        end
    end
    
end


function HeroTalentCell:onTouchBegan(x, y)
    touchPoint.x=x
    touchPoint.y=y
    if touchInside(self.m_touchLayer, x, y) and self.m_aniContainer ~= nil and touchInside(self.m_aniContainer,x,y) and self:isVisible(true) then
        return true
    end
    return false
end

function HeroTalentCell:onTouchMoved(x, y)
end

function HeroTalentCell:onTouchEnded(x, y)

    if math.abs(touchPoint.x-x)>10 or math.abs(touchPoint.y-y)>10 then
        return
    end
    if touchInside(self.m_touchLayer, x, y) then
        if self.m_params.touchCellFunc then
            self.m_params.touchCellFunc(self.m_skillId)
        else
            local luaPath = "game.hero.NewUI_v2.HeroTalentPopUpView"
            package.loaded[luaPath] = nil
            local HeroTalentPopUpView = Drequire(luaPath)
            local talentUpdate = HeroTalentPopUpView:create(self.m_skillId,self.m_heroId,self.m_canUseTable,self.m_nowGroup)
             PopupViewController:addPopupView(talentUpdate)
         end

    end
end

return HeroTalentCell
