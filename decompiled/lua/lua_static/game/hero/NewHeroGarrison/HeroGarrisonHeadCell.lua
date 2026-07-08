local HeroManager = require("game.hero.HeroManager")
local pregressWidth = 540
local iconWidth = 130
local civilIconWidth = 80
local cellTitlePosY = 333
-------------------------------------------- HeroGarrisonHeadCell Start --------------------------------------------
local HeroGarrisonHeadCell = class("HeroGarrisonHeadCell", function()
    return cc.Layer:create()
end)

function HeroGarrisonHeadCell:create(info , isShowAll, officeLevel, isSelected )
    local ret = HeroGarrisonHeadCell.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonHeadCell_ui"):create(ret)
    if ret:initView(info, isShowAll, officeLevel, isSelected) == false then
      return nil
    end
    return ret
end

function HeroGarrisonHeadCell:initView(info, isShowAll, officeLevel, isSelected )
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    -- self:setContentSize(self.ui.m_heroHeadBg:getContentSize())
    self:setSwallowsTouches(false)

    self.ui.node_particle:setScale(0.8)
    self.officeLevel = officeLevel
    self.isShowAll = isShowAll
    self.m_heroId = ""
    self.m_data = info
    self.isSelected = 1
    if not self.m_data.id or self.m_data.id == "" then
        return false
    end
    if self.m_data.isSelected then
        self.isSelected = self.m_data.isSelected
    end
    local heroOrder = tonumber(self.officeLevel)
    if self.m_data.heroOrderList[heroOrder] and self.m_data.heroOrderList[heroOrder] ~="" then
        self.m_heroId = self.m_data.heroOrderList[heroOrder]
    end

    if self.officeLevel and tonumber(self.officeLevel) == 1 then
        self.ui.m_nameLabel:setString(getLang("169907"))
        -- if self.m_data.master and self.m_data.master ~= "" then
        --     self.m_heroId = self.m_data.master
        -- end
    end
    if self.officeLevel and tonumber(self.officeLevel) == 2 then
        -- if self.m_data.adjutant and self.m_data.adjutant ~= "" then
        --     self.m_heroId = self.m_data.adjutant
        -- end
        self.ui.m_nameLabel:setString(getLang("169908"))
    end
    if self.officeLevel and tonumber(self.officeLevel) >= 3 then
        -- if self.m_data.executive and self.m_data.executive ~= "" then
        --     self.m_heroId = self.m_data.executive
        -- end
        self.ui.m_nameLabel:setString(getLang("169909"))
    end
    self.m_heroInfo = nil
    local heroInfoTbl = HeroManager.getHeroInfo()
    if heroInfoTbl then
        for k,v in pairs(heroInfoTbl) do
            if tonumber(k) == tonumber(self.m_heroId) then
                self.m_heroInfo = v
                break
            end
        end
    end

    self.ui.m_lockLabel:setColor(cc.c3b(255,255,255))
    self.ui.m_lockLabel:setVisible(false)
    self.ui.m_addSprite:setVisible(false)
    self.ui.m_lvNode:setVisible(false)
    self.ui.m_headNode:setVisible(false)
    self.ui.m_expLabel:setVisible(false)
    if self.isShowAll and tonumber(self.isShowAll) == 1 and self.m_heroInfo and self.m_heroInfo.level and tonumber(self.m_heroInfo.level) > 0 then
        self.ui.m_lvNode:setVisible(true)
        self.ui.m_expLabel:setVisible(true)
        self.ui.m_lvLabel:setString("Lv." .. self.m_heroInfo.level)
        self.ui.m_expLabel:setString(getLang("169913" , self:getExpAddById(self.officeLevel)))
    end

    local heroName = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", self.m_heroId, "name")
    self.ui.m_heroName:setString(getLang(heroName))

    local unLockTxt = self:getUnlockDescById(self.officeLevel)
    if unLockTxt ~= "" then
        self.ui.m_lockLabel:setVisible(true)
        self.ui.m_lockLabel:setString(unLockTxt)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_heroHeadBg, true)
        self.ui.m_nameLabel:setColor(cc.c3b(126 , 126 , 126))
    elseif self.m_heroId and self.m_heroId ~= "" then
        self.ui.m_headNode:setVisible(true)
        local heroIcon = HeroManager.createHeroHead(self.m_heroId)
        if heroIcon then
            heroIcon:setAnchorPoint(cc.p(0.5, 0))
            self.ui.m_headNode:addChild(heroIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", heroIcon, 120, true)
        end
        self.ui.m_nameLabel:setColor(cc.c3b(238 , 182 , 13))
    else 
        self.ui.m_addSprite:setVisible(true)
    end
    --particle
    self.ui.node_particle:removeAllChildren()
    for i=1,3 do
        local particle = ParticleController:call("createParticle", "NDayPackage_"..(i - 1))
        particle:setPosition(cc.p(0,0))
        particle:setContentSize(cc.size(9999, 9999))
        self.ui.node_particle:addChild(particle)
    end
    self.ui.node_particle:setVisible(false)
    if self.isSelected and self.officeLevel and self.isShowAll and tonumber(self.isShowAll) == 1 and tonumber(self.isSelected) == tonumber(self.officeLevel) then
        self.ui.node_particle:setVisible(true)
    end
    return true
end

function HeroGarrisonHeadCell:getUnlockDescById( officeLevelId )
    local unLockDialog = ""
    local tempDialog = ""
    local tempDesc = ""
    if self.m_data.pos_unlock then 
        local unLockTbl = string.split(self.m_data.pos_unlock , "|")--="1;0;0|2;1;15|3;2;20"
        if unLockTbl and #unLockTbl > 0 then
            for k,v in pairs(unLockTbl) do
                local dialogTbl = string.split(v , ";")--=2;1;15
                if dialogTbl and #dialogTbl == 3 and dialogTbl[1] and dialogTbl[2] and dialogTbl[3] then
                    if tonumber(dialogTbl[1]) == tonumber(officeLevelId) then
                        -- 1--城堡等级
                        -- 2--文明等级
                        -- 3--领主等级
                        if tonumber(dialogTbl[2]) == 1 then
                            local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
                            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
                            if mainCityLv < tonumber(dialogTbl[3]) then
                                tempDialog = "169900"
                                tempDesc = dialogTbl[3]
                            else
                                tempDialog = ""
                            end
                        elseif tonumber(dialogTbl[2]) == 2 then
                            local curPrestige = CivilizationController:getCivilizationPrestige()
                            local curCivType = CivilizationController:getCivilizationType()
                            if curCivType ~= 0 and curCivType > 0 then
                                local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
                                if level < tonumber(dialogTbl[3]) then
                                    local civilData = CCCommonUtilsForLua:getGroupByKey("reputation_level")
                                    for b,d in pairs(civilData) do
                                        if d.reputation_level and tonumber(d.reputation_level) == tonumber(dialogTbl[3]) then
                                            tempDesc = getLang(d.dialog)
                                            if d.value and d.value ~= "" then
                                                tempDesc = tempDesc .. getLang(d.value)
                                            end
                                            break
                                        end
                                    end
                                    tempDialog = "169901"
                                else
                                    tempDialog = ""
                                end
                            end
                        elseif tonumber(dialogTbl[2]) == 3 then
                            local playerInfo = globalData:getProperty("playerInfo")
                            local level = playerInfo:getProperty("level")
                            if level < tonumber(dialogTbl[3]) then
                                tempDialog = "169902"
                                tempDesc = dialogTbl[3]
                            else
                                tempDialog  = ""
                            end
                        end
                        if tempDialog ~= "" then
                            unLockDialog = getLang(tempDialog , tempDesc)
                            break
                        end
                    end
                end
            end
        end
    end 
    return unLockDialog
end

function HeroGarrisonHeadCell:getExpAddById( officeLevelId )-- 1;1500|2;1200|3;1000
    local expAdd = 0
    if self.m_data.pos_exp then
        local expTbl = string.split(self.m_data.pos_exp , "|") -- 1;1500
        if expTbl and #expTbl > 0 then
            for k,v in pairs(expTbl) do
                local expInside = string.split(v , ";")
                if expInside and #expInside and expInside[1] and expInside[2] then
                    if tonumber(expInside[1]) == tonumber(officeLevelId) then
                        expAdd = tonumber(expInside[2])
                        break
                    end
                end
            end
        end
    end
    return expAdd
end

function HeroGarrisonHeadCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_heroHeadBg, x, y)) then
        self.m_startTouchPt = cc.p(x, y)
        return true
    end
    return false
end

function HeroGarrisonHeadCell:onTouchMoved(x, y)    

end

function HeroGarrisonHeadCell:onTouchEnded(x, y)
    local dis = 10
    if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
        dis = 24
    end
    if (cc.pGetDistance(cc.p(x, y), self.m_startTouchPt) > dis) then
        return
    end
    self:postTouchEvent()
end

function HeroGarrisonHeadCell:postTouchEvent( )
    if self.m_data.id and self.officeLevel and not self.ui.m_lockLabel:isVisible() then
        local pobj = CCDictionary:create()
        pobj:setObject(CCInteger:create(self.m_data.id), "id")
        pobj:setObject(CCInteger:create(self.officeLevel), "officeLevel")
        pobj:setObject(CCString:create(self.m_heroId), "heroId")
        if self.isShowAll then
            if tonumber(self.isShowAll) == 0 then
                CCSafeNotificationCenter:postNotification("heroGarrison_Head_Touched_showAll",pobj)
            elseif tonumber(self.isShowAll) == 1 then
                CCSafeNotificationCenter:postNotification("heroGarrison_Head_Touched",pobj)
            end
        end
    end
end

function HeroGarrisonHeadCell:getCellTouchedBack(ref)
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.officeLevel then
        if self.officeLevel and tonumber(self.officeLevel) == tonumber(dict.officeLevel) and self.isShowAll and tonumber(self.isShowAll) == 1 then
            self.ui.node_particle:setVisible(true)
        else
            self.ui.node_particle:setVisible(false)
        end
    end
end
function HeroGarrisonHeadCell:onEnter(  )
    registerScriptObserver(self, self.getCellTouchedBack, "heroGarrison_Head_Touched")
end

function HeroGarrisonHeadCell:onExit(  )
    unregisterScriptObserver(self, "heroGarrison_Head_Touched")
end

-- 获取引导结点
function HeroGarrisonHeadCell:getGuideNode()
    return self.ui.m_addSprite
end
-------------------------------------------- HeroGarrisonHeadCell End --------------------------------------------

return HeroGarrisonHeadCell
