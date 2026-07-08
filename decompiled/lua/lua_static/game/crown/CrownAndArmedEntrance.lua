
local CrownAndArmedEntrance = class("CrownAndArmedEntrance", 
	function()
        return cc.Layer:create()
	end
	)
CrownAndArmedEntrance.__index =  CrownAndArmedEntrance

local CrownManager = require("game.crown.CrownManager")

function CrownAndArmedEntrance:create()
 local view = CrownAndArmedEntrance.new()
    if  CCCommonUtilsForLua:isFunOpenByKey("unify_battle_power") then
        Drequire("game.crown.CrownAndArmedEntrance_power_ui"):create(view)
    else
       Drequire("game.crown.CrownAndArmedEntrance_ui"):create(view)
    end
    if view:initView() then
        return view
    end
    return false
end

function CrownAndArmedEntrance:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "imperial_crown_face")

    if FunOpenController:isShow("general_crown") then --诸神的恩赐
        self.ui.m_nodeCrown:setVisible(true)
    else
        self.ui.m_nodeCrown:setVisible(false)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("crown_key_load_effect") then
        self.ui.m_nodeCrown:setVisible(false)
    end

    LuaScriptGuideController:getInstance():addUI("PlayerInfo_INF_1", self.ui.m_crownEnterBtn)

    if FunOpenController:isShow("general_armed") then --我的军衔
        --初始化军衔信息
        local arc = ArmedRankController:call("getInstance")
        local armedInfo = arc:call("getArmedRankInfo")
        local level = armedInfo:call("getLevel")
        if level > 0 then
            self.ui.m_armedName:setString(ArmedRankControllerInLua:getArmedLevelName(level))
            self.ui.m_armedIcon:setSpriteFrame(CCLoadSprite:call("getSF", ArmedRankController:call("getArmedLevelIcon", level)))
        else
            self.ui.m_armedNode:setVisible(false)
        end
    else
        self.ui.m_armedNode:setVisible(false)
    end

    return true
end

--[[
    更新王冠信息
]]
function CrownAndArmedEntrance:updateView()
    local sourceData = CrownManager.getCrownSamllCellData(CrownManager.usedForType_Entrance)
    -- dump(sourceData, " CrownAndArmedEntrance sourceData+++")
    --找到当前展示的crown数据
    local sortFunc = function(infoA, infoB)
        local priorityA = 0
        local priorityB = 0
        if infoA.orgState == CrownManager.crownState_active then
            priorityA = 2
        elseif infoA.orgState == CrownManager.crownState_notActive then
            priorityA = 1
        end

        if infoB.orgState == CrownManager.crownState_active then
            priorityB = 2
        elseif infoB.orgState == CrownManager.crownState_notActive then
            priorityB = 1
        end

        if priorityA == priorityB then
            return infoA.index < infoB.index
        end
        return priorityA > priorityB
    end
    table.sort(sourceData, sortFunc)

    local crownInfo = sourceData[1]
    self._crownInfo = crownInfo

    --根据数据更新crown界面
    self.ui.m_iconBoxNode:removeAllChildren()
    local picFrame = CCLoadSprite:call("getSF", crownInfo.crownSmallPic)
    local pic = nil
    if picFrame then
        pic = cc.Sprite:createWithSpriteFrame(picFrame)
        self.ui.m_iconBoxNode:addChild(pic)
        CCCommonUtilsForLua:call("setSpriteGray", pic, crownInfo.orgState == CrownManager.crownState_notHave)
    end

    self.ui.m_nameLabel:setString(crownInfo.crownName)
    self.ui.m_lockSprite:setVisible(crownInfo.orgState == CrownManager.crownState_notHave)
    self.ui.m_sprNomal2:setVisible(false)
    self.ui.m_sprNormal:setVisible(crownInfo.orgState == CrownManager.crownState_notHave or crownInfo.orgState == CrownManager.crownState_notActive)
    self.ui.m_sprActive:setVisible(crownInfo.orgState == CrownManager.crownState_active)
    self.ui.m_statusLabel:setString(crownInfo.crowState)
    self.ui.m_statusLabel:setPositionX(self.ui.m_nameLabel:getPositionX() + self.ui.m_nameLabel:getContentSize().width + 20)
    local txtClr = cc.c3b(222, 222, 222)
    if crownInfo.orgState == CrownManager.crownState_active then 
        txtClr = cc.c3b(132, 233, 170)
    end
    self.ui.m_statusLabel:setColor(txtClr)
    self:updateViewEntrancePower2023()--initParticles
    self:updateRedPoint()
end

function CrownAndArmedEntrance:initParticles()
    --粒子效果
    local tblParticle = {
            {"m_nodePar1","shenqi_1",0,0},{"m_nodePar2","shenqi_2",0,0}
        }
    for _,parInfo in pairs(tblParticle) do 
        self.ui[parInfo[1]]:removeAllChildren()
    end
    if self._crownInfo.orgState == CrownManager.crownState_active then
        for _,parInfo in pairs(tblParticle) do 
            local particle = ParticleController:call("createParticle", parInfo[2])
            if particle then
                self.ui[parInfo[1]]:addChild(particle)
                particle:setContentSize(99999,99999)
                particle:setPosition(parInfo[3],parInfo[4])
                if parInfo[2] == "shenqi_1" then 
                    particle:setScale(0.85)
                end
            end
        end
    end
end

function CrownAndArmedEntrance:updateRedPoint()
    if CrownManager.isOpenDominion() then 
        return 
    end
    self.ui.m_sprRedPoint:setVisible(CrownManager.hasRedPoint(self._crownInfo.crownId))
end

function CrownAndArmedEntrance:onClickCrownEnterBtn()
    if FunOpenController:isUnlock("general_crown", true) then
        local view = Drequire("game.crown.CrownTopView"):create()
        PopupViewController:addPopupInView(view)
        LogController:sendUserBehaviorEvent("general", 1, "crown")
    end
end

function CrownAndArmedEntrance:onClickArmedEnterBtn()
    if FunOpenController:isUnlock("general_armed", true) then
        if CCCommonUtilsForLua:isFunOpenByKey("arab_civilization") and CCCommonUtilsForLua:isFunOpenByKey("armedState_new") then
            local ArmedStateNewView = Drequire("game.MilitaryRank.ArmedStateNewView")
            local view = ArmedStateNewView:create()
            PopupViewController:addPopupInView(view)
        else
            local ArmedStateView = Drequire("game.MilitaryRank.ArmedStateView")
            local view = ArmedStateView:create()
            PopupViewController:addPopupInView(view)
        end
        LogController:sendUserBehaviorEvent("general", 1, "armed")
    end
end

function CrownAndArmedEntrance:onEnter()
    self:updateView()
    registerScriptObserver(self, self.updateView, "crown.active")
    registerScriptObserver(self, self.updateView, CrownManager.msg_getunlockCrownCommand)
    registerScriptObserver(self, self.updateRedPoint, MSG_TOOL_CHANGE)
end

function CrownAndArmedEntrance:onExit()
    unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, CrownManager.msg_getunlockCrownCommand)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

-- 神器迭代入口处理 开关dominion
function CrownAndArmedEntrance:updateViewEntrancePower2023()
    -- Dprint('crownName:', self._crownInfo.crownName, 'crowState:', self._crownInfo.crowState)
    if not CrownManager.isOpenDominion()  then
        self:initParticles()
        return 
    end
    local sf = utils.getSafeSpriteFrame("ICF_shenqi_shenqiiconBG2.png")--激活是蓝色底   ICF_crownSmallCellBg_Normal
    if sf then self.ui.m_sprNormal:setSpriteFrame(sf) end
    self.ui.m_sprNormal:setVisible(true)
    self.ui.m_sprActive:setVisible(false)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprNormal, self._crownInfo.orgState == CrownManager.crownState_notHave)
    self:initDominionActiveEff()
    local dCfg = CrownManager.getDominionDataByCrownId(self._crownInfo.crownId)
    local showOtherDominion = false
    if not table.isNilOrEmpty(dCfg) then
        self:updateDominion(1, dCfg.id)

        local otherDominionList = CrownManager.getOtherDominionId(dCfg.id)
        showOtherDominion = not table.isNilOrEmpty(otherDominionList)
        self.ui.m_pDominion2:setVisible(showOtherDominion)
        if showOtherDominion then
            local rowNum = 3
            local maxRowNum = math.ceil(#otherDominionList/rowNum)
            local minColCount = #otherDominionList%rowNum
            local scaleNum = #otherDominionList > 1 and 0.8 or 1
            for index = 1, 6 do
                local posIndex = index + 1 
                self.ui["m_dominionNode"..posIndex]:setVisible(index<=#otherDominionList)
            end
            for index, value in ipairs(otherDominionList) do
                local idx = index + 1 
                local row = math.floor((index-1)/rowNum+1)
                local col = (index-1)%rowNum+1
                local colCount = row < maxRowNum and rowNum or minColCount
                local pos = self:getOtherDominionPos(row,col,maxRowNum,colCount,#otherDominionList)
                self:updateDominion(idx, value.dominionId, pos, scaleNum)
            end
        end
    end
    self.ui.m_pDominion:setScale(1)
    self.ui.m_pDominion:setPositionX(showOtherDominion and -150 or -40)
    self.ui.m_sprRedPoint:setVisible(false)
end

-- 主神域激活特效
function CrownAndArmedEntrance:initDominionActiveEff()
    if self._crownInfo.orgState ~= CrownManager.crownState_active then
        return
    end
    if not self.dominionActiveAni then
        self.dominionActiveAni = CrownManager.addCrownEff("zsy_zhuangshi",self.ui.m_activeSp)
    end
    if self.dominionActiveAni then
        self.dominionActiveAni:setAnimation(0, "animation", true)
    end
end

-- 更新神域信息 1主;2副
function CrownAndArmedEntrance:updateDominion(posIndex, dominionId, pos, scaleNum)
    if posIndex>7 then return end
    local picName = dominionId.."_dominion_icon.png"--ICF_dominion_54096802.png
    local picFrame = CCLoadSprite:call("getSF", picName)
    local state = CrownManager.getDominionState(dominionId)
    if picFrame then
        local sprNode = self.ui["m_dominionSpr"..posIndex]
        sprNode:setSpriteFrame(picFrame)
        -- CCCommonUtilsForLua:call("setSpriteMaxSize", sprNode, 50, true)
        CCCommonUtilsForLua:call("setSpriteGray", sprNode, state == CrownManager.DominionType.LOCK)
    end
    -- local picBgName = state == CrownManager.DominionType.MAIN and "ICF_shenqi_shenqiiconBG0.png" or "ICF_shenqi_shenqiiconBG1.png" 
    -- local picBgFrame = CCLoadSprite:call("getSF", picBgName)
    -- if picBgFrame then
    --     local sprBgNode = self.ui["m_dominionSprBg"..posIndex]
    --     sprBgNode:setSpriteFrame(picBgFrame)
    --     -- CCCommonUtilsForLua:call("setSpriteGray", sprBgNode, tonumber(state)<=3)
    -- end
    -- self.ui["m_dominionSprBg"..posIndex]:setVisible(picBgName ~= nil)
    local dominionNode = self.ui["m_dominionNode"..posIndex]
    self.ui["m_dominionSpr"..posIndex]:setVisible(picFrame ~= nil)
    dominionNode:setVisible(picFrame ~= nil)

    local showAniState = state ~= CrownManager.DominionType.LOCK
    self.ui["m_dominionAni"..posIndex]:setVisible(showAniState)
    if showAniState then 
        local animationObj = CrownManager.addCrownEff("fsy_lg",self.ui["m_dominionAni"..posIndex])
        if animationObj then
            animationObj:setAnimation(0, "animation", true)
        end
    end
    if pos then
        dominionNode:setPosition(pos)
    end
    if scaleNum then
        dominionNode:setScale(scaleNum)
    end
end

function CrownAndArmedEntrance:getOtherDominionPos(row,col,maxRow,colCount,tNum)
    if tNum <=1 then return ccp(0,0) end
    local posx,posy = 0,0
    if maxRow>1 then
        posy = 35-(row-1)*70
    end
    if colCount>1 then
        posx = -68+(col-1)*68
    end
    return ccp(posx,posy)
end

return CrownAndArmedEntrance



