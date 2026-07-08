--英雄星级技能树状 控制
local HeroStarSkillTreeCtl = class("HeroStarSkillTreeCtl")
local _HeroStarSkillTreeInstance = nil

function HeroStarSkillTreeCtl.getInstance()
    if not _HeroStarSkillTreeInstance then
        _HeroStarSkillTreeInstance = HeroStarSkillTreeCtl.new()
    end
    return _HeroStarSkillTreeInstance
end
function HeroStarSkillTreeCtl:ctor()
  
end
--解锁星际技能子技能
function HeroStarSkillTreeCtl:reqUnlockBaseSkill(  skillId , itemId )
    -- body
    local heroId = CCCommonUtilsForLua:call("getPropById", skillId, "general")
    utils.requestServer( 'newgeneral.baseskillunlock', 
    {{"id",CCInteger:create(tonumber(heroId))},{"baseskillid",CCInteger:create(tonumber(skillId))},
    {"itemId",CCString:create(itemId)}}, nil, function ( tbl )
    dump(tbl,"unlockBaseSkill-----",10)
    self:parseUnlockBaseSkill(tbl)
    end ,nil)
    
end
function HeroStarSkillTreeCtl:parseUnlockBaseSkill(tbl)
    local heroId = tbl.infoDic.id

    local data = HeroManager.getHeroInfoById(heroId)
    if nil ~= data then
        local id = tbl.id 
        local level = tonumber(tbl.level )
        if "" ~= id and level > 0 then
            data.baseSkillLevelMp[id] = level
        end
    end
    HeroManager.refreshRefine(tbl)
    -- CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
    CCSafeNotificationCenter:call("postNotification", "hero_info_back_upskill", CCString:create(tbl.infoDic.baseskillid))
end

function HeroStarSkillTreeCtl:setConditionIcon(parent,heroId,skillId,touchCallBack,isUnlock)
    local unlockData = self:getSkillCondition(heroId,skillId)
    local picWidth = 150
    for i,v in ipairs(unlockData) do
        if touchCallBack then
            --创建按钮
            local btn = cc.ControlButton:create()
            btn:setPreferredSize(cc.size(94,94))
            btn:setAnchorPoint(cc.p(0.5, 0.5))
            CCCommonUtilsForLua:call("setButtonSprite", btn, "a_null.png")
        
            local function onSure( ... )
                if touchCallBack then
                    touchCallBack(v[1])
                end
            end
            btn:setPositionX((i - 1) * picWidth)
            btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
            parent:addChild(btn)
        end
        --bg
        local iconBg = CCLoadSprite:createSprite("BG_jinengkuang_bai.png")
        local iconRBg = CCLoadSprite:createSprite("K_touxiangkuang01.png")
        iconBg:setPositionX((i - 1) * picWidth)
        iconRBg:setPositionX((i - 1) * picWidth)
        parent:addChild(iconBg)
        parent:addChild(iconRBg)
        --icon
        
        local frameName = CCCommonUtilsForLua:getPropById(skillId,"frame")

        if not string.isNilOrEmpty(frameName) then
            local frame = frameName ..".png"
            local frameSpr = CCLoadSprite:createSprite(frame)
            if  not isUnLock then 
             CCCommonUtilsForLua:setSpriteGray(frameSpr, true);
             end 
        
            parent:addChild(frameSpr)
        end


        local icon = CCCommonUtilsForLua:getPropById(v[1],"icon")..".png"
        local iconSpr = CCLoadSprite:createSprite(icon,13)
        iconSpr:setPositionX( (i - 1) * picWidth)
        parent:addChild(iconSpr)

        if  not isUnLock then 
             CCCommonUtilsForLua:setSpriteGray(iconSpr, true);
        end 
        
       
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 100, true)
        --label
        local lableStr = "Lv."
        lableStr = lableStr..v[2]
        local label = cc.LabelTTF:create(lableStr, "Arial", 18)
        label:setPosition(ccp((i - 1) * picWidth,-70))  
        parent:addChild(label)

    end
    parent:setPositionX(parent:getPositionX() - picWidth / 2 * (#unlockData -1))
end
function HeroStarSkillTreeCtl:isStarSkill(heroId,skillId)
    local heroInfo = HeroManager.getHeroInfoById(heroId,skillId)
    if nil == heroInfo then
        return false
    end
    skillId = tostring(skillId)
    local skillInfo = NewHeroBaseSkillInfo.new(skillId)
    local star =  skillInfo:getObtainStarOfHero()
    return star ~= 10000 ,star
end
function HeroStarSkillTreeCtl:getSkillLv(heroId,skillId)
    local heroInfo = HeroManager.getHeroInfoById(heroId,skillId)
    if nil == heroInfo then
        return 0
    end
    local isStarSkill,star = self:isStarSkill(heroId,skillId)
    if not  isStarSkill then
        --不是星级技能
        if nil ~= heroInfo.baseSkillLevelMp[skillId] then
            return heroInfo.baseSkillLevelMp[skillId]
        end
    else
        --是星级技能
        local nowStar = heroInfo:getCurStar()
        if nowStar >= star then
            --已获得
            return  heroInfo.baseSkillLevelMp[skillId] or 1
        end
    end
    return 0
end
function HeroStarSkillTreeCtl:getSkillCondition( heroId,skill_id )
    -- body
    local temp = {}
    local condition = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",skill_id,"condition_skill")
    if condition ~= "" then
        temp = string.splitNSep(condition,"|;")
    end
    return temp
end
function HeroStarSkillTreeCtl:isSkillCanUnlock(heroId,skill_id)
    
    local temp  = self:getSkillCondition(heroId,skill_id)
    if table.isNilOrEmpty(temp) then
        return true
    end
    for i,v in ipairs(temp) do
        local lv = self:getSkillLv(heroId,v[1])
        if lv >= tonumber(v[2]) then
            return true
        end
    end
    return false
end

function HeroStarSkillTreeCtl:getIsLiang(heroId,rootId,relationId)
    local temp  = self:getSkillCondition(heroId,relationId)
    for i,v in ipairs(temp) do
        local lv = self:getSkillLv(heroId,v[1])
        if rootId == v[1] and lv >= tonumber(v[2]) then
            return true
        end
    end
end
function HeroStarSkillTreeCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function HeroStarSkillTreeCtl:isOpen( heroId )
   local id  = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId,"skill_show_UI")
   return id ~= ""
end






return HeroStarSkillTreeCtl
