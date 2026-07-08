local FactionMassWarCell = class("FactionMassWarCell", cc.TableViewCell)

local FactionMassWarHeadCell = Drequire("game.NewWorld.FactionMassWarHeadCell")
local YuanJunInfoLua = Drequire("game.NewWorld.YuanJunInfoLua")

function FactionMassWarCell:create()
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceActive_face")
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    local view = FactionMassWarCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionMassWarCell.ccbi",1,nil,true,
    { "onClickClose", "onBtnGo"})
    view:initView()
    return view
end

function FactionMassWarCell:ctor()
    -- self.ctrl = require("game.NightCity.control.NCTaskController").getInstance()
    --  CCCommonUtils::getEffectValueByNum(ALLIANCE_TEAM_MEMBER_MAX));
end

function FactionMassWarCell:getEffectTeamMember()
    if self.teamMemberEffect == nil then
        self.teamMemberEffect = CCCommonUtilsForLua:call("getEffectValueByNum", 143)   -- ALLIANCE_TEAM_MEMBER_MAX
    end

    return self.teamMemberEffect
end

function FactionMassWarCell:initView()
    self.drawFigureFuncList = {}
    self.drawFigureFuncList[WorldCityType.WORLD_CUP_CLASH_CIVILIZATION] = self.drawFigureForClashCivilization
    if CCCommonUtilsForLua:isFunOpenByKey("morale_new_flag") then
        self.ui.m_moraleTopNode:setVisible(true)
        self.ui.m_moraleButtonNode:setVisible(true)
        self.hasMorale = true
    else
        self.ui.m_moraleTopNode:setVisible(false)
        self.ui.m_moraleButtonNode:setVisible(false)
        self.hasMorale = false
    end
end

function FactionMassWarCell:refreshCell(info, idx)    
    self.m_info = info
    local massInfo = info.massInfo
    -- if massInfo.m_territoryFlag == "true" then       非领地战
    local type = massInfo.m_battleType      -- 0 个人进攻， 1 个人防守，2 组队进攻 3 组队防守
    self.ui.m_signNode:setVisible(type < 2)
    self.ui.m_teamNode2:setVisible(type >= 2)
    self.ui.m_targetTitle:setString(getLang("115224"))
    local flagIcon = ""
    local pName = ""
    local posXY = ""

    self.ui.m_teamHeadNode1:removeAllChildren()
    self.ui.m_teamHeadNode2:removeAllChildren()

    if massInfo.m_mySide == 1 then
        flagIcon = "Allance_team_jindutiao01.png";
        local pt = WorldController:call("getPointByIndex", tonumber(massInfo.m_attackId))
        self.ui.m_sTxt3:setString(string.join("", tostring(pt.x), ",", tostring(pt.y)))
        pt = WorldController:call("getPointByIndex", tonumber(massInfo.m_targetId))
        local temp = string.join("", tostring(pt.x), ",", tostring(pt.y))
        self.ui.m_sTxt4:setString(temp)
        self.ui.m_teamTargetPosTxt1:setString(temp)
                
        local color = cc.c3b(255,35,35)
        self.ui.m_sTitleTxt:setColor(color)
        self.ui.m_sStatusTxt:setColor(color)
        self.ui.m_sTimeTxt:setColor(color)
        
        self.ui.m_teamTitleTxt:setColor(color)
        self.ui.m_teamStatusTxt:setColor(color)
        self.ui.m_teamTimeTxt:setColor(color)
                
        pName = massInfo:getAttackAllianceName()
        self.ui.m_teamTxt1:setString(pName .. massInfo.m_attackName)
        
        pName = massInfo:getTargetAllianceName()
        self.ui.m_teamTxt3:setString(pName .. massInfo.m_targetName)

        if type == 3 then
            if massInfo.m_targetType == WorldCityType.Throne 
                or massInfo.m_targetType == WorldCityType.Trebuchet 
                or massInfo.m_targetType == WorldCityType.crossthrone_blessing_tower 
                or massInfo.m_targetType == WorldCityType.crossthrone_curse_tower 
                or (massInfo.m_targetType >= WorldCityType.Crystal and  massInfo.m_targetType <= WorldCityType.TransferPoint)
            then
                self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_kingBattleAttack.png"))
                self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_kingBattleDefense.png"))
            else
                self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
                self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))
            end
        else
            self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
            self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))
        end
        
        
        self.ui.m_sTitleTxt:setString(getLang("115220"))
        local titleKey = "108582"

        if massInfo.m_IsSuperRally ~= 0 then
            -- self.ui.m_teamTitleTxt:setString(getLang("163000"))
            titleKey = "163000"
            self.ui.m_teamTitleTxt:setColor(cc.c3b(255,184,33))
            self.ui.m_teamStatusTxt:setColor(cc.c3b(255,184,33))
            self.ui.m_teamTimeTxt:setColor(cc.c3b(255,184,33))
        end

        if massInfo.m_specialMass == 1 then
            -- self.ui.m_teamTitleTxt:setString(getLang("165056"))
            titleKey = "165056"
        end

        if massInfo.m_faction ~= "" then
            local txt = string.join("",  getLang("52248030", massInfo.m_faction), getLang(titleKey))
            self.ui.m_teamTitleTxt:setString(txt)
        else
            self.ui.m_teamTitleTxt:setString(getLang(titleKey))
        end
        self.ui.m_teamAttNode:setVisible(true)
        self.ui.m_teamAttNode2:setVisible(true)
        self.ui.m_teamDefNode:setVisible(false)
        self.ui.m_teamDefNode2:setVisible(false)
    else
        flagIcon = "Allance_team_jindutiao02.png";
        pt = WorldController:call("getPointByIndex", tonumber(massInfo.m_targetId))
        local temp = string.join("", tostring(pt.x), ",", tostring(pt.y))
        self.ui.m_sTxt3:setString(temp)
        self.ui.m_teamTargetPosTxt1:setString(temp)

        local titleKey = "108582"
        if not massInfo.m_isHelp then
            local pt = WorldController:call("getPointByIndex", tonumber(massInfo.m_attackId))
            self.ui.m_sTxt4:setString(string.join("", tostring(pt.x), ",", tostring(pt.y)))
            self.ui.m_sTitleTxt:setString(getLang("115221"))    --防御
            -- self.ui.m_teamTitleTxt:setString(getLang("115221"))
            titleKey = "115221"
        else
            self.ui.m_sTitleTxt:setString(getLang("610007"))    -- 求援
            self.ui.m_teamTitleTxt:setString(getLang("610007"))
            titleKey = "610007"
        end

        if massInfo.m_faction ~= "" then
            local txt = string.join("",  getLang("52248030", massInfo.m_faction), getLang(titleKey))
            self.ui.m_teamTitleTxt:setString(txt)
        else
            self.ui.m_teamTitleTxt:setString(getLang(titleKey))
        end

        local color = cc.c3b(61,164,198)
        self.ui.m_sTitleTxt:setColor(color)
        self.ui.m_sStatusTxt:setColor(color)
        self.ui.m_sTimeTxt:setColor(color)
        
        self.ui.m_teamTitleTxt:setColor(color)
        self.ui.m_teamStatusTxt:setColor(color)
        self.ui.m_teamTimeTxt:setColor(color)

        pName = massInfo:getAttackAllianceName()
        self.ui.m_teamTxt3:setString(pName .. massInfo.m_attackName)
        
        pName = massInfo:getTargetAllianceName()
        self.ui.m_teamTxt1:setString(pName .. massInfo.m_targetName)

        if type == 3 then
            if massInfo.m_targetType == WorldCityType.Throne 
                or massInfo.m_targetType == WorldCityType.Trebuchet 
                or massInfo.m_targetType == WorldCityType.crossthrone_blessing_tower 
                or massInfo.m_targetType == WorldCityType.crossthrone_curse_tower 
                or (massInfo.m_targetType >= WorldCityType.Crystal and  massInfo.m_targetType <= WorldCityType.TransferPoint)
            then
                self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_kingBattleAttack.png"))
                self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_kingBattleDefense.png"))
            else
                self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
                self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))
            end
        else
            self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
            self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))
        end
        self.ui.m_teamAttNode:setVisible(false)
        self.ui.m_teamAttNode2:setVisible(false)
        self.ui.m_teamDefNode:setVisible(true)
        self.ui.m_teamDefNode2:setVisible(true)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("alliancewar_new") then
        self.ui.m_nodeTargetAtt:setVisible(massInfo.m_mySide==1)
        self.ui.m_nodeTargetDef:setVisible(massInfo.m_mySide==2)
    end
    
    local name = massInfo.m_targetName
    if string.len(name) > 13 then
        name = string.sub(name, 0, 12)
        name = name .. "..."
    end
    self.ui.m_teamTargetTxt:setString(name)
    
    self.ui.m_cityIconNode:removeAllChildren()
    local cityClipper = CCClipNode:call("create", 136, 136)
	cityClipper  = tolua.cast(cityClipper , "cc.Node")
    cityClipper:setPosition(cc.p(-136/2, -136/2))
	self.ui.m_cityIconNode:addChild(cityClipper)

	local cityNode = CCNode:create()
    cityNode:setScale(0.8)
    cityClipper:addChild(cityNode)
    
    -- int level = m_info->getTargetCityLevel();
    -- int mapIndex = 3;
    local targetType = massInfo.m_targetType
    if self.drawFigureFuncList[targetType] then
        self.drawFigureFuncList[targetType](self, cityNode, tonumber(massInfo.m_targetId))
    -- else
        -- self:drawFigureForClashCivilization(cityNode)
    end

    local nameStr = ""
    pName = ""
    local offX1 = 0
    local offX2 = 0
    if type == 0 then
        self.ui.m_sAttNode:setVisible(true)
        self.ui.m_sDefNode:setVisible(false)
        self:createAttackPic(self.ui.m_head1)
        self:createTargetPic(self.ui.m_head2)
        
        pName = massInfo:getAttackAllianceName()..massInfo.m_attackName
        if string.len(pName) > 12 then
            pName = string.sub(pName, 0, 9)
            pName = pName .. "..."
        end
        self.ui.m_sTxt1:setString(pName)
        
        pName = massInfo:getTargetAllianceName().. massInfo.m_targetName
        if string.len(pName) > 12 then
            pName = string.sub(pName, 0, 9)
            pName = pName .. "..."
        end
        self.ui.m_sTxt2:setString(pName)
        self.ui.m_signSpr1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png")) 
    elseif type == 1 then
        self.ui.m_sAttNode:setVisible(false)
        self.ui.m_sDefNode:setVisible(true)
        self:createAttackPic(self.ui.m_head2)
        self:createTargetPic(self.ui.m_head1)

        pName = massInfo:getAttackAllianceName()..massInfo.m_attackName
        if string.len(pName) > 12 then
            pName = string.sub(pName, 0, 9)
            pName = pName .. "..."
        end
        self.ui.m_sTxt2:setString(pName)
        
        pName = massInfo:getTargetAllianceName().. massInfo.m_targetName
        if string.len(pName) > 12 then
            pName = string.sub(pName, 0, 9)
            pName = pName .. "..."
        end
        self.ui.m_sTxt1:setString(pName)
    elseif type == 2 then
        local numSoldier = #massInfo.m_reinforce + 1
        self.ui.m_teamTxt4:setString(tostring(numSoldier))
        self.ui.m_moraleButton:setString(self:getMoraleStr(massInfo.m_def_morale))
        local useNum = 0
        local worldTime = GlobalDataCtr.getWorldTime()
        local hTime = (massInfo.m_waitTime - worldTime)
        local marchArmy = {}


        for i, yuan in pairs(massInfo.m_member) do
            local arraivalTime = yuan.m_arrivalTime - worldTime
            if hTime < 0 and arraivalTime > 0 and yuan.m_isLeader == false then
            else
                marchArmy[#marchArmy + 1] = yuan
            end
        end
        useNum = #marchArmy

        local maxNum = GlobalDataCtr.world_alliance_war_k2 + self:getEffectTeamMember()
        local limitNum = useNum
        if useNum < 5 and useNum < maxNum then
            limitNum = limitNum + 1
        end
        if limitNum > 5 then
            limitNum = 5
        end

        for i = 1, limitNum do
            local iconStr = ""
            local uid = ""
            local picfraId
            local picVer = 0
            if useNum>=5 and i== limitNum and limitNum < maxNum then
                iconStr = "ICON_jiahao"
            else
                if i <= useNum then
                    local yuan = marchArmy[i]
                    iconStr = yuan.m_pic
                    uid = yuan.m_uid
                    picVer = yuan.m_picVer
                    picfraId = yuan.m_picfraId
                    if iconStr=="" or iconStr=="0" then
                        iconStr = "g044"
                    end
                else
                    iconStr = "ICON_jiahao"
                end
            end
            local cell = FactionMassWarHeadCell:create(iconStr,uid,picVer,picfraId)
            cell:setPosition(cc.p(80*(i-1),-40))
            local x, y = cell:getPosition()
            self.ui.m_teamHeadNode1:addChild(cell)
        end
        self.ui.m_teamTxt2:setString(CC_ITOA(useNum))
        self.ui.m_moraleTop:setString(self:getMoraleStr(massInfo.m_atk_morale))
        if useNum > 5 then
            useNum = 5
        end
        offX1 = useNum*58
        
        local yuan = YuanJunInfoLua.new()
        yuan.m_pic = massInfo.m_targetPic
        yuan.m_uid = massInfo.m_targetUid
        yuan.m_picVer = massInfo.m_targetPicVer
        yuan.m_picfraId = massInfo.m_targetpicfraId
        
        local armys = {}
        armys[1] = yuan

        for i, mem in pairs(massInfo.m_reinforce) do
            armys[#armys + 1] = mem
        end
        num = #armys
        if num > 5 then
             num = 5
        end

        for i = 1, num do
            local yuan = armys[i]
            local iconStr = yuan.m_pic
            local uid = yuan.m_uid
            local picVer = yuan.m_picVer
            local picfraId = yuan.m_picfraId
                    
            local cell = FactionMassWarHeadCell:create(iconStr,uid,picVer,picfraId)
            cell:setPosition(cc.p(80*(i-1),-40))
            self.ui.m_teamHeadNode2:addChild(cell)
        end

    elseif type == 3 then       -- 组队防御
        local numSoldier = #massInfo.m_member
        self.ui.m_teamTxt4:setString(tostring(numSoldier))
        self.ui.m_moraleButton:setString(self:getMoraleStr(massInfo.m_atk_morale))
        numSoldier = #massInfo.m_reinforce + 1
        self.ui.m_teamTxt2:setString(tostring(numSoldier))
        self.ui.m_moraleTop:setString(self:getMoraleStr(massInfo.m_def_morale))

        local num = #massInfo.m_member
        local mType = -1
        num = num > 5 and 5 or num

        for i = 1, num do
            local iconStr = ""
            local uid = ""
            local picfraId
            local picVer = 0
            if num>=5 and i== 5 and massInfo.m_maxSoldiers ~= massInfo.m_currSoldiers then
                iconStr = "ICON_jiahao"
            else
                local yuan = massInfo.m_member[i]
                iconStr = yuan.m_pic
                uid = yuan.m_uid
                picVer = yuan.m_picVer
                picfraId = yuan.m_picfraId
                if iconStr=="" or iconStr=="0" then
                    iconStr = "g044"
                end
            end
            local cell = FactionMassWarHeadCell:create(iconStr,uid,picVer,picfraId)
            cell:setPosition(cc.p(80*(i-1),-40))
            self.ui.m_teamHeadNode2:addChild(cell)
        end
        offX2 = num*58

        local yuan = YuanJunInfoLua.new()
        yuan.m_pic = massInfo.m_targetPic
        yuan.m_uid = massInfo.m_targetUid
        yuan.m_picVer = massInfo.m_targetPicVer
        yuan.m_picfraId = massInfo.m_targetpicfraId

        local armys = {}
        armys[1] = yuan
        for i, mem in pairs(massInfo.m_reinforce) do
            armys[#armys + 1] = mem
        end
        num = #armys
        limitNum = num
        if num < 5 and massInfo.m_maxSoldiers ~= massInfo.m_currSoldiers then
            limitNum = limitNum + 1
        end
        if limitNum > 5 then
             limitNum = 5
        end
        
        for i = 1, limitNum do
            local iconStr = ""
            local uid = ""
            local picfraId
            local picVer = 0
            if num>=5 and i==5 and massInfo.m_maxSoldiers ~= massInfo.m_currSoldiers then
                iconStr = "ICON_jiahao"
            else
                if i <= num then
                    local yuan = armys[i]
                    iconStr = yuan.m_pic
                    uid = yuan.m_uid
                    picVer = yuan.m_picVer
                    picfraId = yuan.m_picfraId
                    if iconStr=="" or iconStr=="0" then
                        iconStr = "g044"
                    end
                else
                    iconStr = "ICON_jiahao"
                end
            end
            local cell = FactionMassWarHeadCell:create(iconStr,uid,picVer,picfraId)
            cell:setPosition(cc.p(80*(i-1),-40))
            self.ui.m_teamHeadNode1:addChild(cell)
        end
    end

    self:showUpdateTime()
end

function FactionMassWarCell:showUpdateTime()
    local massInfo = self.m_info.massInfo
    local worldTime = GlobalDataCtr.getWorldTime()
    local haveTime = massInfo:getWaitTime() - worldTime
    if haveTime > 0 then
        utils.attachCDForLabel( self.ui.m_sTimeTxt,  haveTime ,nil,nil,nil,nil )
        utils.attachCDForLabel( self.ui.m_teamTimeTxt,  haveTime ,nil,nil,nil,nil )
        -- self.ui.m_sTimeTxt:setString(CC_SECTOA(haveTime));
        if massInfo.m_isHelp then
            self.ui.m_sStatusTxt:setString(getLang("610008",""))
        else
            self.ui.m_sStatusTxt:setString(getLang("115130",""))
        end

        self.ui.m_teamStatusTxt:setString(getLang("115130",""))
    else
        local marchTime = massInfo:getMarchTime() - worldTime
        if marchTime > 0 then
            utils.attachCDForLabel( self.ui.m_sTimeTxt,  marchTime ,nil,nil,nil,nil )    
            utils.attachCDForLabel( self.ui.m_teamTimeTxt,  marchTime ,nil,nil,nil,nil )    
            self.ui.m_sStatusTxt:setString(getLang("115131",""))
            self.ui.m_teamStatusTxt:setString(getLang("115131",""))
        end
    end
end

function FactionMassWarCell:drawFigureForClashCivilization(cityNode, targetId)
    local ctrl = require("game.NewWorld.FactionController").getInstance()
    local index = ctrl:getIndexByPoint(targetId)
    local icon = ctrl:getIconByIndex(index)
    CCLoadSprite:call("loadResource", icon, CCLoadSpriteType.CCLoadSpriteType_AVATARICON)
    local iconSpr = CCLoadSprite:createSprite(icon)
    cityNode:addChild(iconSpr)
    iconSpr:setPosition(68/cityNode:getScale(), 68/cityNode:getScale());
    iconSpr:setScale(1.5)
end

function FactionMassWarCell:drawFigureForCityTile(cityNode)
end

function FactionMassWarCell:createHFHeadImgNode(node, uid, picVer, size)
    local m_headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        m_headImgNode:call(
            "initHeadImgUrl2",
            node,
            CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
            1.0,
            size,
            true
        )
    end
end

function FactionMassWarCell:createAttackPic(baseNode)
    local massInfo = self.info
    local iconStr = massInfo.m_attackPic
    local uid = massInfo.m_attackUid
    local picVer = massInfo.m_attackPicVer
    if iconStr == "" or iconStr=="0" then
        iconStr = "g044";
    end
    -- iconStr.append(".png");
    local pic = CCLoadSprite:createSprite(iconStr..".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 94)
    baseNode:addChild(pic)
    self:createHFHeadImgNode(baseNode, uid, picVer, 94)
end


function FactionMassWarCell:createTargetPic(baseNode)
    local massInfo = self.info
    local iconStr = massInfo.m_targetPic
    local uid = massInfo.m_targetUid
    local picVer = massInfo.m_targetPicVer
    if iconStr == "" or iconStr=="0" then
        iconStr = "g044";
    end
    -- iconStr.append(".png");
    local pic = CCLoadSprite:createSprite(iconStr..".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 94)
    baseNode:addChild(pic)
    self:createHFHeadImgNode(baseNode, uid, picVer, 94)
end

function FactionMassWarCell:getMoraleStr(morale)
    if self.hasMorale then
        return tostring(GlobalDataCtr.moraleBase + morale)
    else
        return ""
    end
end

function FactionMassWarCell:onBtnGo()
    local massInfo = self.m_info.massInfo
    -- local pointIndex = massInfo.m_isHelp and atoi(massInfo.m_targetId) or atoi(massInfo.m_attackId)
    local pointIndex = atoi(massInfo.m_targetId)
	local point = WorldController:call("getPointByIndex", pointIndex)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.m_info.pointId)
    end
    PopupViewController:call("removeAllPopupView")
end

return FactionMassWarCell