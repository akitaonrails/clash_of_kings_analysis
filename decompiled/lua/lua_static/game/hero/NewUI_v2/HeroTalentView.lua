-- 【英雄天赋】

HeroTalentViewLua = HeroTalentViewLua or {}
ccb["HeroTalentViewLua"] = HeroTalentViewLua

local HeroTalentCell = Drequire("game.hero.NewUI_v2.HeroTalentCell")
local HeroManager = Drequire("game.hero.HeroManager")

local cellWidth = 80
local cellHeight = 244
local cellContentWidth = 164
local cellContentHeight = 233
local addCellNum = 0

local Utils = Drequire('game.formationTrain.utils.Utils')

local HeroTalentView = class("HeroTalentView",
    function()
        return PopupBaseView:create()
    end
)
HeroTalentView.__index = HeroTalentView


local HeroTalentObsoleteView = class("HeroTalentObsoleteView",cc.Layer)

function HeroTalentView:create(heroId,skillId)
    local view = HeroTalentView.new()
    Drequire("game.hero.NewUI_v2.HeroTalentView_ui"):create(view, 0)
    if view:initView(heroId,skillId) == false then
        return false
    end
    return view
end

function HeroTalentView:initView(heroId,skillId)
    self.mainNode = cc.Node:create()
    
   

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("HeroTalentView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    
    self.m_heroId = "" 
    if heroId ~= nil then
        self.m_heroId = heroId
    else 
        return false
    end


    if  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_ab") then 
        self.mTalentIsObsolete = HeroManager.getHeroTalentIsObsolete(heroId)
        local  heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
        if heroInfo  and  self.mTalentIsObsolete then
         
        local cellBack = function()
               HeroManager.nowSkillId = ""
               HeroManager.resetTalent(tonumber(self.m_heroId),true)
               self.layer:removeFromParentAndCleanup(true)
            
        end 
        local isFree = heroInfo.state == HeroState.Free 
        self.layer = HeroTalentObsoleteView:create(isFree,cellBack)
        self.layer:setZOrder(10000)
        self:addChild(self.layer)
        end 
    end 
    self = tolua.cast(self, "PopupBaseView")
    self.m_targetSkillId = skillId
    self.m_targetSkillPosY = 0
    self.m_canUseTable = {}
    self:setTabsId()
    self.nowTab = self.firstTab
    self:changeTabLayout() 
    HeroManager.nowSkillId = ""
    self.isInit = true

    self:addScrollView()
    self:initLogic(false)

    return true
end


function HeroTalentView:showAnimation(pos)

     self.m_uiTitle =  UIComponent:call("getInstance"):getProperty("m_uiTitle")
     local particle = Utils.createParticle('petupgrade_lizituowei2')
     particle:setZOrder(999999)
     particle:setPositionY(-40)
     self.m_uiTitle:addChild(particle)

    -- 动画
    -- local node = Utils.createParticle('petupgrade_lizituowei1')
    -- node:setPosition(pos)
    -- self.ui.m_pNodeSpineStart:addChild(node)
    -- local beziercofig = {}
    -- -- end
    -- local endx = self.ui.m_pNodeSpineEnd:getPositionX()
    -- local endy = self.ui.m_pNodeSpineEnd:getPositionY()
	-- beziercofig[3] = cc.p(endx,endy)
    -- --cc.p(endx,endy)
    -- -- control
    -- beziercofig[1] = cc.p(pos.x, pos.y/2)
    -- beziercofig[2] = beziercofig[1]
    -- local forward = cc.BezierTo:create(1, beziercofig)
    -- forward = tolua.cast(forward, "cc.ActionInterval")
    -- node:runAction(cc.Sequence:create(cc.DelayTime:create(0.8),forward, cc.CallFunc:create(function ()
    --    self.ui.m_pNodeSpineEnd:removeAllChildren()
    --    local particle = Utils.createParticle('petupgrade_lizituowei2')
    --    self.ui.m_pNodeSpineEnd:addChild(particle)
    -- end), cc.RemoveSelf:create()))
end


--修改顶部tab布局，如果只有一个则隐藏掉整个tab
function HeroTalentView:changeTabLayout()
    if self.tabCount == 1 then 
        self.ui.m_upNode:setVisible(false)
        local bottomContentSize = CCSize(640, self.ui.m_container:getContentSize().height+128)
        self.ui.m_container:setContentSize(bottomContentSize)
        self.ui.m_aniContainer:setContentSize(bottomContentSize)
        self.ui.m_tipParentNode:setPositionY(self.ui.m_tipParentNode:getPositionY()+128)
        self.ui.m_decBgSprite:setPositionY(self.ui.m_decBgSprite:getPositionY()+160)

        if self.firstTab then 
            self.nowTab = self.firstTab
        elseif self.secondTab then 
            self.nowTab = self.secondTab
        elseif self.thirdTab then 
            self.nowTab = self.thirdTab
        end
    end
end

function HeroTalentView:setTabsId( )
    self.tabCount = 0
    local tabsTable = CCCommonUtilsForLua:getPropById(self.m_heroId,"general_ab")--88203;88204;88205
    tabsVec = string.split(tabsTable, ";")
    if tabsVec[1] then
        self.firstTab = tabsVec[1]
        self.tabCount = self.tabCount + 1
    end    
    if tabsVec[2] then
        self.secondTab = tabsVec[2]
        self.tabCount = self.tabCount + 1
    end
    if tabsVec[3] then
        self.thirdTab = tabsVec[3]
        self.tabCount = self.tabCount + 1
    end
end

function HeroTalentView:addCell(nowTab)
    local intTab = atoi(nowTab)
    if intTab == 0 then
        return
    end
    local intFirst = atoi(self.firstTab)
    local intSecond = atoi(self.secondTab)
    local intThird = atoi(self.thirdTab)
    if intTab == intFirst then
        self.ui.m_tab1:setEnabled(false)
        self.ui.m_tab2:setEnabled(true)
        self.ui.m_tab3:setEnabled(true)
        self.ui.m_ViewBgLayer:setColor(cc.c3b(255,0,0))
    elseif intTab == intSecond then
        self.ui.m_tab1:setEnabled(true)
        self.ui.m_tab2:setEnabled(false)
        self.ui.m_tab3:setEnabled(true)
        self.ui.m_ViewBgLayer:setColor(cc.c3b(0,0,255))
    elseif intTab == intThird then
        self.ui.m_tab1:setEnabled(true)
        self.ui.m_tab2:setEnabled(true)
        self.ui.m_tab3:setEnabled(false) 
        self.ui.m_ViewBgLayer:setColor(cc.c3b(0,255,0))
    end

    self.ui.m_parNode:removeAllChildren()
    for i=1,3 do
        if nil~= self.ui.m_parNode then
           local particle1
            if intTab == intSecond then
                particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_B_"..i)
            elseif intTab == intThird then
                particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_G_"..i)
            else
                particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_R_"..i)
            end
           if nil ~= particle1 then
               self.ui.m_parNode:addChild(particle1)
               particle1:setPosition(CCPoint(0, 0))
            end
        end
    end

    if self.m_scrollView ~= nil  then
        self.mainNode:removeAllChildren(true)
    end

    self.nowTab = nowTab

    local tipStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_ab",self.nowTab, "description"))
    local label = cc.LabelTTF:create(tipStr, "Arial", 18)
    label:setColor(cc.c3b(147,147,147))
    label:setAnchorPoint(CCPoint(0.5,0.5))
    self.ui.m_tipsNode:removeAllChildren()
    self.ui.m_tipsNode:addChild(label)

    local skills = CCCommonUtilsForLua:call("getPropByIdGroup","general_ab",self.nowTab, "skill");
    local posStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_ab",self.nowTab, "position");
    local relationStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_ab",self.nowTab, "relation");

    local posVector;
    local relationVector;
    local vector1;
    local vector2;
    local vector;

    vectorSkills = string.split(skills, "|")
    vectorPosStr = string.split(posStr, "|")
    vectorRelationStr = string.split(relationStr, "|")

    local skillNum = #vectorSkills
    local i = 1
    local j = 1

    --计算addcellHeight
    local lastNum = #vectorPosStr
    -- 策划需求，需要判断技能等级，超过最大等级的不再显示
    local m_heroTable = HeroManager.getHeroInfo()
    self.m_heroInfo = m_heroTable[self.m_heroId]
    -- dump(self.m_heroInfo, "hero info+++")
    local heroMaxLevel = tonumber(self.m_heroInfo.max_level)
    while(i < skillNum + 1) do
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --pos坐标
        local posVector = string.split(vectorPosStr[i], ";" );
        local x = atoi(posVector[2]) * cellWidth
        local y = atoi(posVector[1]) * -cellHeight

        --skillId
        local skillId = vectorSkills[i]
        local talent = HeroManager.getHeroTalentInfo(self.m_heroId)
        --self.m_canUseTable --是否可用table表
        local canUse = false

        self.m_canUseTable[tostring(vectorSkills[1])] = true
        if talent ~= nil and talent[skillId] ~= nil  and talent[skillId] == tonumber(CCCommonUtilsForLua:getPropById(skillId,"max_lv")) then
            canUse = true
            if i <= #vectorRelationStr then
                local relationV = string.split(vectorRelationStr[i], ";" );
                if relationV == nil then
                else 
                    for i,v in ipairs(relationV) do
                        if v ~= nil then 
                            self.m_canUseTable[tostring(v)] = canUse

                        end

                    end
                end
            end
        end

        local tabNum = 1
        if intTab == intSecond then
            tabNum = 2
        elseif intTab == intThird then
            tabNum = 3
        end
        
        local herotalentcell = HeroTalentCell:create(skillId,self.m_heroId, self.m_canUseTable, tabNum,self.ui.m_aniContainer,self.nowTab)
        self.mainNode:addChild(herotalentcell,-i)
        herotalentcell:setPosition(x,y )
        if self.m_targetSkillId ~= "" and self.m_targetSkillId == skillId then
            for i=0,2 do
                local particle = ParticleController:call("createParticle", "NewPageGuid_"..tostring(i))
                herotalentcell:addChild(particle)
                particle:setPosition(cellContentWidth / 2, cellContentHeight / 2)
            end
            self.m_targetSkillPosY = y
            MyPrint("HeroTalentView:addCell self.m_targetSkillPosY is "..tostring(self.m_targetSkillPosY))
        end

        local beEnd = false
        local nextSkillId = vectorSkills[i + 1]
        if nextSkillId and i ~= skillNum then
            local nextLearn_lv = tonumber(CCCommonUtilsForLua:getPropById(nextSkillId,"learn_lv")) or 0
            if nextLearn_lv > heroMaxLevel then
                beEnd = true
            end
        else
            beEnd = true
        end

        --cell划线
        --判断releation
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        local relationV = string.split(vectorRelationStr[i], ";" );
        
        -- 是否在最后一层
        local beEndFloor = beEnd or not relationV or #relationV == 0 or relationV[1] == "nil"

        --分支大于1
        if beEnd then
        elseif #relationV > 1 then --分支
            --black
            -- left
            local leftLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
            leftLine:setAnchorPoint(CCPoint(1,0.5))
            leftLine:setScaleY(0.5)
            leftLine:setScaleX(0.8)
            herotalentcell:addChild(leftLine)
            leftLine:setPositionX(cellContentWidth / 2)

            --right
            local rightLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
            rightLine:setAnchorPoint(CCPoint(0,0.5))
            rightLine:setScaleY(0.5)
            rightLine:setScaleX(0.8)
            herotalentcell:addChild(rightLine)
            rightLine:setPositionX(cellContentWidth / 2)

            --color
            -- left
            local leftLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
            leftLine:setAnchorPoint(CCPoint(1,0.5))
            leftLine:setScaleY(0.5)
            leftLine:setScaleX(0.8)
            herotalentcell:addChild(leftLine)
            leftLine:setPositionX(cellContentWidth / 2)
            leftLine:setTag(3)

            --right
            local rightLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
            rightLine:setAnchorPoint(CCPoint(0,0.5))
            rightLine:setScaleY(0.5)
            rightLine:setScaleX(0.8)
            herotalentcell:addChild(rightLine)
            rightLine:setPositionX(cellContentWidth / 2)
            rightLine:setTag(4)

            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(cellContentWidth / 2)

            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(-rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 + 3)

            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)

            --color
            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(cellContentWidth / 2)
            flower:setTag(5)

            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(-rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 + 3)
            flower:setTag(6)

            --flower
            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)
            flower:setTag(7)

        elseif #relationV == 1 then--后缀拐弯
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --遍历
            for a,b in ipairs(vectorSkills) do
                if tonumber(b) == tonumber(relationV[1]) then -- a=4
                    local nextPosX = string.split(vectorPosStr[a],";")[2]
                    if nextPosX ~= posVector[2] then 
                        --划线right
                        if nextPosX > posVector[2] then 
                            --right
                            local rightLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
                            rightLine:setAnchorPoint(CCPoint(0,0.5))
                            rightLine:setScaleY(0.5)
                            rightLine:setScaleX(0.8)
                            herotalentcell:addChild(rightLine)
                            rightLine:setPositionX(cellContentWidth / 2)

                            --color
                            local rightLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
                            rightLine:setAnchorPoint(CCPoint(0,0.5))
                            rightLine:setScaleY(0.5)
                            rightLine:setScaleX(0.8)
                            herotalentcell:addChild(rightLine)
                            rightLine:setPositionX(cellContentWidth / 2)
                            rightLine:setTag(4)

                             --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)

                            --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)

                            --color
                            --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)
                            flower:setTag(5)

                            --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)
                            flower:setTag(6)

                        else --left
                            local leftLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
                            leftLine:setAnchorPoint(CCPoint(1,0.5))
                            leftLine:setScaleY(0.5)
                            leftLine:setScaleX(0.8)
                            herotalentcell:addChild(leftLine)
                            leftLine:setPositionX(cellContentWidth / 2)

                            --color
                            local leftLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
                            leftLine:setAnchorPoint(CCPoint(1,0.5))
                            leftLine:setScaleY(0.5)
                            leftLine:setScaleX(0.8)
                            herotalentcell:addChild(leftLine)
                            leftLine:setPositionX(cellContentWidth / 2)
                            leftLine:setTag(3)

                             --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)

                            --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu01.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(-leftLine:getContentSize().width * 0.8 + cellContentWidth / 2 + 3)

                            --color
                            --flower
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)
                            flower:setTag(5)

                            --flower，本不想再加一个。。。但是还好～
                            local flower = CCLoadSprite:createSprite("DEC_jinengshu02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(-leftLine:getContentSize().width * 0.8 + cellContentWidth / 2 + 3)
                            flower:setTag(6)
                        end
                    end
                end
            end
        end        

        --上下线
        local linePointX = cellContentWidth / 2 
        local linePointY = cellContentHeight / 2
        local linePoint = CCPoint(linePointX,linePointY)
        --up
        if i ~= 1 then--最上面的cell不划线
            --现在的cell xy已知
            local upLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
            upLine:setAnchorPoint(CCPoint(0,0.5))
            upLine:setScale(0.6)
            upLine:setRotation(-90)
            upLine:setPosition(linePoint)
            herotalentcell:addChild(upLine,-999)

            --color
            local upLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
            upLine:setAnchorPoint(CCPoint(0,0.5))
            upLine:setScale(0.6)
            upLine:setRotation(-90)
            upLine:setPosition(linePoint)
            herotalentcell:addChild(upLine,-999)
            upLine:setTag(1)
        end
        --down
        if beEndFloor == false then--最下面的cell不划线
            local downLine = CCLoadSprite:createSprite("DEC_jinengshu04.png")
            downLine:setAnchorPoint(CCPoint(0,0.5))
            downLine:setScale(0.6)
            downLine:setRotation(90)
            downLine:setPosition(linePoint)
            herotalentcell:addChild(downLine,-999)

            --color
            local downLine = CCLoadSprite:createSprite("DEC_jinengshu03.png")
            downLine:setAnchorPoint(CCPoint(0,0.5))
            downLine:setScale(0.6)
            downLine:setRotation(90)
            downLine:setPosition(linePoint)
            herotalentcell:addChild(downLine,-999)
            downLine:setTag(2)
        end

        --线隐藏逻辑
        if nil == self.m_canUseTable[tostring(skillId)]  then --未解锁
            for i=1,4 do
                local line = herotalentcell:getChildByTag(i)
                if line ~= nil then
                    line:setVisible(false)
                end
            end

            for i=5,7 do
                local flower = herotalentcell:getChildByTag(i)
                if flower ~= nil then
                    flower:setVisible(false)
                end
            end
        else--解锁
            if talent ~= nil and nil ~= talent[skillId] and tonumber(talent[skillId]) == tonumber(CCCommonUtilsForLua:getPropById(skillId,"max_lv")) then--满
  
            else
                for i=2,4 do
                    local line = herotalentcell:getChildByTag(i)
                    if line ~= nil then
                        line:setVisible(false)
                    end
                end

                for i=5,7 do
                    local flower = herotalentcell:getChildByTag(i)
                    if flower ~= nil then
                        flower:setVisible(false)
                    end
                end
            end
        end

        --当前cell动作  

        if tonumber(HeroManager.nowSkillId) == tonumber(skillId) and talent[HeroManager.nowSkillId] ~= nil and tonumber(talent[HeroManager.nowSkillId]) == tonumber(CCCommonUtilsForLua:getPropById(HeroManager.nowSkillId,"max_lv")) then
            for i=2,4 do
                local line = herotalentcell:getChildByTag(i)
                if line ~= nil then
                    line:setVisible(true)
                    --action
                    line:setScale(0.1)
                    local scaleAct = cc.ScaleTo:create(1,0.8,0.5)
                    if i == 2 then
                        line:setScale(0.1)
                        scaleAct = cc.ScaleTo:create(1,0.6,0.6)
                    end
                    
                    line:runAction(scaleAct)
                end
            end
            for i=5,7 do
                local flower = herotalentcell:getChildByTag(i)
                if flower ~= nil then
                    flower:setVisible(true)
                end
            end
        end

        --下一个cell动作
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --遍历
        if talent ~= nil and talent[HeroManager.nowSkillId] ~= nil and tonumber(talent[HeroManager.nowSkillId]) == tonumber(CCCommonUtilsForLua:getPropById(HeroManager.nowSkillId,"max_lv")) then
            for a,b in ipairs(vectorSkills) do
                if tonumber(b) == tonumber(HeroManager.nowSkillId) then
                    local nextSkills = string.split(vectorRelationStr[a],";")
                    for c,d in ipairs(nextSkills) do--"85101;85102"
                        if tonumber(d) == tonumber(skillId) then
                            local line = herotalentcell:getChildByTag(1)
                            if line ~= nil then
                                line:setVisible(true)
                                --action
                                
                                line:setScale(0.1)
                                scaleAct = cc.ScaleTo:create(1,0.6,0.6)
                                
                                line:runAction(scaleAct)
                                --粒子效果
                                for i=1,8 do
                                    if nil~= herotalentcell then
                                       local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/ScienceOut_"..i)
                                       
                                       if nil ~= particle1 then
                                           herotalentcell:addChild(particle1)
                                           particle1:setPosition(CCPoint(cellContentWidth / 2, cellContentHeight / 2))
                                        end
                                    end
                                end

                            end
                        end
                    end
                end
            end
        end
        
        if beEnd then
            lastNum = i
            break
        else
            i = i + 1
        end
    end
    local lastPos = vectorPosStr[lastNum] --"1;4"
    addCellNum = string.split(lastPos, ";" )[1];--15
    self.mainNode:setContentSize(CCSize(self.ui.m_container:getContentSize().width,cellHeight * addCellNum))
    self.mainNode:setPosition(cc.p(-cellWidth,cellHeight * addCellNum))     
    self.m_scrollView:setContentSize(self.mainNode:getContentSize())
    self.m_scrollView:setContentOffset(cc.p(0,self.ui.m_container:getContentSize().height - self.m_scrollView:getContentSize().height )) 
end

function HeroTalentView:addScrollView()
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:addChild(self.mainNode)
    if self.m_scrollView ~= nil then
        self.m_scrollView:setViewSize(CCSize(self.ui.m_container:getContentSize().width,self.ui.m_container:getContentSize().height))
        self.m_scrollView:setPosition(cc.p(0,0))
        self.m_scrollView:ignoreAnchorPointForPosition(true)
        self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_scrollView:setBounceable(true)
        self.ui.m_container:addChild(self.m_scrollView);  
    end
end

function HeroTalentView:getTabPointsByTabNum(tabNum)
    local groupId = self.firstTab--88203
    local groupPoint = 0
    if tabNum == 2 then
        groupId = self.secondTab
    elseif tabNum == 3 then
        groupId = self.thirdTab
    end

    local skills = CCCommonUtilsForLua:getPropById(groupId, "skill");
    local vectorSkills = string.split(skills, "|")--"85100|85101|85102|85103"
    local talent = HeroManager.getHeroTalentInfo(self.m_heroId)-- {"85100" = 5}

    for i,v in ipairs(vectorSkills) do
        if talent ~= nil and talent[vectorSkills[i]] ~= nil then
            groupPoint = tonumber(talent[vectorSkills[i]]) + groupPoint
        end
    end
    return groupPoint
end

function HeroTalentView:initLogic(isRefresh)    
    self.m_canUseTable = {}
    local offset = self.m_scrollView:getContentOffset()
    MyPrint("HeroTalentView:initLogic offset.y is "..tostring(offset.y))
    offset.y = math.max(self.m_scrollView:minContainerOffset().y, math.min(self.m_scrollView:maxContainerOffset().y, offset.y))
    self:addCell(self.nowTab)   
    if isRefresh then
        self.m_scrollView:setContentOffset(offset)
    elseif self.m_targetSkillId ~= "" then
        MyPrint("HeroTalentView:initLogic self.m_targetSkillId is "..tostring(self.m_targetSkillId))
        local tabId = CCCommonUtilsForLua:call("getPropById", self.m_targetSkillId, "general_ab")
        self:addCell(tabId)
        MyPrint("HeroTalentView:initLogic self.m_targetSkillPosY is "..tostring(self.m_targetSkillPosY))
        MyPrint("HeroTalentView:initLogic minContainerOffset.y is "..tostring(self.m_scrollView:minContainerOffset().y))
        MyPrint("HeroTalentView:initLogic maxContainerOffset.y is "..tostring(self.m_scrollView:maxContainerOffset().y))
        offset.y = self.ui.m_container:getContentSize().height - self.m_scrollView:getContentSize().height - self.m_targetSkillPosY - self.ui.m_container:getContentSize().height / 2
        if offset.y > self.m_scrollView:maxContainerOffset().y then
            offset.y = self.m_scrollView:maxContainerOffset().y
        elseif offset.y < self.m_scrollView:minContainerOffset().y then
            offset.y = self.m_scrollView:minContainerOffset().y
        end
        MyPrint("HeroTalentView:initLogic offset.y is "..tostring(offset.y))
        self.m_scrollView:setContentOffset(offset)
    end

    --UI
    self.ui.m_tabTxt1:setString(getLang(CCCommonUtilsForLua:getPropById(self.firstTab, "name")))
    self.ui.m_tabTxt2:setString(getLang(CCCommonUtilsForLua:getPropById(self.secondTab, "name")))
    self.ui.m_tabTxt3:setString(getLang(CCCommonUtilsForLua:getPropById(self.thirdTab, "name")))   

    local m_heroTable = HeroManager.getHeroInfo()
    self.m_heroInfo = m_heroTable[self.m_heroId]
    if self.m_heroInfo.talentPoint == nil then
        self.leftPoint = 0
    else
        self.leftPoint = self.m_heroInfo.talentPoint
    end
    local titleStr = getLang("105031")..":"..self.leftPoint
    self:setTitleName(titleStr)
    -- self.ui.m_expTxt:setString(titleStr)

    --tab技能点
    local skillPoint1 = self:getTabPointsByTabNum(1)
    self.ui.m_tabValue1:setString(tostring(skillPoint1))
    local skillPoint2 = self:getTabPointsByTabNum(2)
    self.ui.m_tabValue2:setString(tostring(skillPoint2))
    local skillPoint3 = self:getTabPointsByTabNum(3)
    self.ui.m_tabValue3:setString(tostring(skillPoint3))

    --resetbutton
    self.ui.m_btnResetText:setString(getLang("105447"))
    self.ui.m_skillResetBtn:setEnabled(true)
    if skillPoint1 == 0 and skillPoint2 == 0 and skillPoint3 == 0 then
        self.ui.m_skillResetBtn:setEnabled(false)       
    end

    if self.m_heroInfo.obtain == true then
        if self.m_heroInfo.state == HeroState.Dead or self.m_heroInfo.state == HeroState.Captured then
            self.ui.m_skillResetBtn:setEnabled(false)
        end
    end

    local toolInfo = ToolController:call("getToolInfoForLua",200040)
    local toolNum = 0
    local toolNum = toolInfo:call("getCNT")
    if toolNum > 0 then --技能书可用
        self.ui.m_goldIcon:setVisible(false)
        local bookSpr = CCLoadSprite:createSprite(CCCommonUtilsForLua:call("getIcon", "200040"))
        bookSpr:setScale(0.4)
        self.ui.m_resetNode:addChild(bookSpr)
        self.ui.m_btnReseValue:setString("1")
    else
        self.ui.m_goldIcon:setVisible(true)

        local goldNum = CCCommonUtilsForLua:call("getGoldBuyItem","200040")
        self.ui.m_btnReseValue:setString(tostring(goldNum))
    end
end

function HeroTalentView:onChangeSkillBtnClick()

end

function HeroTalentView:onTabClick1()
    HeroManager.nowSkillId = ""
    self.m_targetSkillId = ""
    self.m_targetSkillPosY = 0
    self:addCell(self.firstTab)
end

function HeroTalentView:onTabClick2()
    HeroManager.nowSkillId = ""
    self.m_targetSkillId = ""
    self.m_targetSkillPosY = 0
    self:addCell(self.secondTab)
end

function HeroTalentView:onTabClick3()
    HeroManager.nowSkillId = ""
    self.m_targetSkillId = ""
    self.m_targetSkillPosY = 0
    self:addCell(self.thirdTab)
end

function HeroTalentView:onSkillReset()
    local function confirmFunc()
        HeroManager.nowSkillId = ""
        HeroManager.resetTalent(tonumber(self.m_heroId))
    end
    YesNoDialog:show(getLang("169689"), confirmFunc)

end
function HeroTalentView:onEnter()
    self:call("showCloseBtn", true)

    local function onRefresh( ref )
        self:initLogic(true)
    end
    local handler = self:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
      
    --  local function onResetTalent( ref )
    --     self:showAnimation(ccp(0,0))
    -- end
    -- local handler1 = self:registerHandler(onResetTalent)
    -- CCSafeNotificationCenter:registerScriptObserver(self, handler1, "hero_ResetTalent")
    MyPrint("HeroTalentView:onEnter registerScriptObserver")    
end

function HeroTalentView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
 --   CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_ResetTalent")
    self:call("showCloseBtn", false)
end
function HeroTalentView:onTouchBegan(x, y)
    if touchInside(self.ui.m_aniContainer ,x, y) == true then
        MyPrint("cjy touch inside")
        return false
    end

    return false
end

function HeroTalentView:onTouchMoved(x, y)
end

function HeroTalentView:onTouchEnded(x, y)

end

------------------------HeroTalentObsoleteView------------------------------------
function HeroTalentObsoleteView:create(isFree,callBack)
    local view = HeroTalentObsoleteView.new()
    utils.getExtendClass( 'Template_ui' ):create(view,'HeroTalentObsoleteView.ccbi',0,nil,true,{'onButtonReset'})
    view:initView(isFree,callBack)
    return view
end 

function HeroTalentObsoleteView:initView(isFree,callBack)
    self.m_isFree = isFree
    self.m_callBack = callBack
    
    local str = getLang("53109811")
    --self.m_isFree and getLang("53109811") or getLang("53109808")

    self.ui.m_pLabelTittle:setString(getLang("53109807"))

    self.ui.m_pLabelDes:setString(str)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton8,getLang("53109810"))

end 

function HeroTalentObsoleteView:onButtonReset()
    if self.m_callBack ~= nil then
        self.m_callBack()
    end
   
end 
return HeroTalentView