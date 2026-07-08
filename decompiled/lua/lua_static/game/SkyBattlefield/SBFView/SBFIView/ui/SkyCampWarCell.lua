--阵营战争详情
local SkyCampWarCell = class("SkyCampWarCell", function()
    return  CCLayer:create()
end)

local ccud = cc.UserDefault:getInstance()
local R = tostring
local AllianceTeamInfoLua = Drequire("game.NewWorld.AllianceTeamInfoLua")
local YuanJunInfoLua = Drequire("game.NewWorld.YuanJunInfoLua")
local FactionMassWarHeadCell = Drequire("game.NewWorld.FactionMassWarHeadCell")

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
function SkyCampWarCell:ctor()

end
function SkyCampWarCell:create()
    local view = SkyCampWarCell.new()
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)
    CCLoadSprite:call("doResourceByCommonIndex", 507, true)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")	
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarCell_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function SkyCampWarCell:initView()
   
    self.m_isClickMosnter = false
    self.m_headImgNode = HFHeadImgNode:call("create")
    self.ui.m_moraleTopNode:setVisible(false)
    self.ui.m_moraleButtonNode:setVisible(false)

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)


    return true
end

function SkyCampWarCell:onTouchBegan(x, y) 
    
    if isTouchInside(self.ui.m_pControlButton4, ccp(x, y)) then return  false end
    
    if (isTouchInside(self.ui.m_pSpriteTouch, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end
 
    return false
end 


function SkyCampWarCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
  

    local data = {}
    data.teamId = self.massInfo.m_teamId
    data.isMoveTag = self.isMoveTag

    local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    warCtl:openSkyCampWarDetailView(data)
    -- local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarDetailView"):create(data)
    -- PopupViewController:addPopupInView(view)

end
 
function SkyCampWarCell:getMoveTagPos()

    if self.m_tagMarchData then 
       local x , y  = self.m_tagMarchData:getLocation()

       if x and y then 
        local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
        return point
       end 
       
    end
    return ccp(-1,-1) 
end 

function SkyCampWarCell:onControlButton4()
    local pos = nil 
    if self.isMoveTag then 
         pos = self:getMoveTagPos()
    else 
         pos = WorldController:call("getPointByIndex", tonumber(self.massInfo.m_targetId))    
    end 
    
    if pos and pos.x~= -1 and  pos.y~= -1 then 
        PopupViewController:call("forceClearAll", true)
        if SceneController:call("getCurrentSceneId") == 11 then
            local point = WorldController:call("getPointByIndex", tonumber(pos))
            WorldMapView:call("gotoTilePoint", pos)
        else
            if  not self.isMoveTag then 
                SceneController:call("gotoScene", 11, false, true, tonumber(self.massInfo.m_targetId))
            end 
        end
    end 

end 
function SkyCampWarCell:updateView(warInfo)
  
    self.warInfo = warInfo
    self.m_freshRally = true 
    
    self.massInfo = AllianceTeamInfoLua.new(self.warInfo)
    self.m_battlType  = self.massInfo.m_battleType
      
    self.isMoveTag = ( self.massInfo.m_isSkyCaravan == 1 )  --是否为移动点
    self:closeSchedule()
    if self.isMoveTag then 
      
        self.m_tagMarchData = SBFMController.getInstance():getMarchInfo(self.massInfo.m_caravanUuid)
        if  not self.v_scheduleId then 
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        end 
      
    end 

    if warInfo.view_type == 10 then return end 
    self.ui.m_head1:removeAllChildren()
    self.ui.m_head2:removeAllChildren()
    self.ui.m_teamHeadNode1:removeAllChildren()
    self.ui.m_teamHeadNode2:removeAllChildren()
    self.ui.m_tHeadNode2:removeAllChildren()
    self.ui.m_teamNode2:setVisible(false)
    self.ui.m_territoryNode:setVisible(false)
    self.ui.m_shieldNode:setVisible(false)
   
    self.ui.m_signNode:setVisible(self.m_battlType < 2)
    self.ui.m_teamNode2:setVisible(self.m_battlType >= 2)
    self.ui.m_targetTitle:setString(getLang("115224"))
    
    self.m_isAttackBoss = self.warInfo.isboss
    local flagIcon = ""
    local pName = ""
    local posXY = ""

    self.ui.m_teamHeadNode1:removeAllChildren()
    self.ui.m_teamHeadNode2:removeAllChildren()

    if   self.massInfo.m_mySide == 1  then

        flagIcon = "Allance_team_jindutiao01.png";
        local pt = WorldController:call("getPointByIndex", tonumber(self.massInfo.m_attackId))
        self.ui.m_sTxt3:setString(string.join("", tostring(pt.x), ",", tostring(pt.y)))
        pt = WorldController:call("getPointByIndex", tonumber(self.massInfo.m_targetId))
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
        
        pName = self:getAttackAllianceName()
        self.ui.m_teamTxt1:setString(pName .. self.massInfo.m_attackName or "")
        
        pName = self:getTargetAllianceName()
        self.ui.m_teamTxt3:setString(pName .. self.massInfo.m_targetName or "")
        
        self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
        self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))

        self.ui.m_sTitleTxt:setString(getLang("115220"))
        local titleKey = "108582"

        if  self.massInfo.m_IsSuperRally ~= 0 then
            -- self.ui.m_teamTitleTxt:setString(getLang("163000"))
            titleKey = "163000"
            self.ui.m_teamTitleTxt:setColor(cc.c3b(255,184,33))
            self.ui.m_teamStatusTxt:setColor(cc.c3b(255,184,33))
            self.ui.m_teamTimeTxt:setColor(cc.c3b(255,184,33))
        end



        if  self.massInfo.m_faction ~= "" then
            local txt = string.join("",  getLang("52248030", self.massInfo.m_faction), getLang(titleKey))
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
        pt = WorldController:call("getPointByIndex", tonumber(self.massInfo.m_targetId))
        local temp = string.join("", tostring(pt.x), ",", tostring(pt.y))
        self.ui.m_sTxt3:setString(temp)
        self.ui.m_teamTargetPosTxt1:setString(temp)

        local titleKey = "108582"
        if not self.massInfo.m_isHelp then
            local pt = WorldController:call("getPointByIndex", tonumber(self.massInfo.m_attackId))
            self.ui.m_sTxt4:setString(string.join("", tostring(pt.x), ",", tostring(pt.y)))
            self.ui.m_sTitleTxt:setString(getLang("115221"))    --防御
            -- self.ui.m_teamTitleTxt:setString(getLang("115221"))
            titleKey = "115221"
        else
            self.ui.m_sTitleTxt:setString(getLang("610007"))    -- 求援
            self.ui.m_teamTitleTxt:setString(getLang("610007"))
            titleKey = "610007"
        end

        if self.massInfo.m_faction ~= "" then
            local txt = string.join("",  getLang("52248030", self.massInfo.m_faction), getLang(titleKey))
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

        pName = self:getAttackAllianceName()
        self.ui.m_teamTxt3:setString(pName .. self.massInfo.m_attackName)
        
        pName = self:getTargetAllianceName()
        self.ui.m_teamTxt1:setString(pName .. self.massInfo.m_targetName)
      
        self.ui.m_teamAction1:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_attack01.png"))
        self.ui.m_teamAction2:initWithSpriteFrame(CCLoadSprite:call("getSF", "icon_Allance_team_defense02.png"))

        
        self.ui.m_teamAttNode:setVisible(false)
        self.ui.m_teamAttNode2:setVisible(false)
        self.ui.m_teamDefNode:setVisible(true)
        self.ui.m_teamDefNode2:setVisible(true)
    end 

   
  --  self.ui.m_teamTargetTxt:setString(name)
--
    self.ui.m_cityIconNode:removeAllChildren()
    local cityClipper = CCClipNode:call("create", 136, 136)
	cityClipper  = tolua.cast(cityClipper , "cc.Node")
    cityClipper:setPosition(cc.p(-136/2, -136/2))
	self.ui.m_cityIconNode:addChild(cityClipper)

	local cityNode = CCNode:create()
    cityNode:setScale(0.8)
    cityClipper:addChild(cityNode)

    if self.m_isAttackBoss then  --如果是boss

		local monsterName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.massInfo.m_monsterId, "name")
        local monsterInfo =  WorldController:call("getMonsterInfoById", self.massInfo.m_monsterId)
  
        if nil ~= monsterInfo then
            local frame = monsterInfo:call("getBustFrame")
            if nil ~= frame then
                local spr = cc.Sprite:createWithSpriteFrame(frame)
                spr:setScale(0.4)
                spr:setPosition(ccp(78,58))
                CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
                cityNode:addChild(spr)
            end
        end
        self.ui.m_teamTargetTxt:setString(getLang(monsterName))
       
     else  

        if self.isMoveTag then  
            
            local name  = ""
            if self.m_tagMarchData  and self.m_tagMarchData.marchType == 168 then 
                name  = getLang("148040")
            end 
            local picName = self:getCityTargerPicAndName()
            local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName)
            local spr = cc.Sprite:createWithSpriteFrame(frame)
            spr:setPosition(ccp(68,68))
            --CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
            cityNode:addChild(spr)

             self.ui.m_teamTargetTxt:setString(name)
        else 
            local name = self.massInfo.m_targetName
            if string.len(name) > 13 then
                name = string.sub(name, 0, 12)
                name = name .. "..."
            end
             
            if tonumber(self.massInfo.m_targetType)  == WorldCityType.CityTile then 
                 local spr = self:createTargetPic(self.massInfo)
                 spr:setPosition(ccp(68,68))
                 cityNode:addChild(spr)
                 self.ui.m_teamTargetTxt:setString(name)
            else 
                local picName = self:getCityTargerPicAndName()
                local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName)
                local spr = cc.Sprite:createWithSpriteFrame(frame)
                spr:setScale(0.4)
                spr:setPosition(ccp(68,68))
                --CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
                cityNode:addChild(spr)
                self.ui.m_teamTargetTxt:setString(name)
            end 
        end 
       
     end 
      
     
     self:setTeamView()
     
end


function SkyCampWarCell:getEffectTeamMember()
    if self.teamMemberEffect == nil then
        self.teamMemberEffect = CCCommonUtilsForLua:call("getEffectValueByNum", 143)   -- ALLIANCE_TEAM_MEMBER_MAX
    end

    return self.teamMemberEffect
end

function SkyCampWarCell:onBtnGo()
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


function SkyCampWarCell:getMoraleStr(morale)
    if self.hasMorale then
        return tostring(GlobalDataCtr.moraleBase + morale)
    else
        return ""
    end
end


function SkyCampWarCell:setTeamView()

    local massInfo = self.massInfo

    if self.m_battlType == 2 then
        local numSoldier = #massInfo.m_reinforce + 1
        self.ui.m_teamTxt4:setString(tostring(numSoldier))
        self.ui.m_moraleButton:setString(self:getMoraleStr(massInfo.m_def_morale))
        local useNum = 0
        local worldTime = GlobalDataCtr.getWorldTime()
        local hTime = (massInfo.m_waitTime - worldTime)
        local marchArmy = {}


        for i, yuan in pairs(massInfo.m_member) do
            local arraivalTime = (yuan.m_arrivalTime  or 0 ) - worldTime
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
        if  self.m_isAttackBoss then 
            local monsterName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.massInfo.m_monsterId, "monster")
           -- local monsterInfo =  WorldController:call("getMonsterInfoById", self.massInfo.m_monsterId)
                local layer = cc.Node:create()
                local frame1 = cc.SpriteFrameCache:getInstance():getSpriteFrame("BG_zhuangbeiwaikuang.png")
                if nil ~= frame1 then
                    local spr = cc.Sprite:createWithSpriteFrame(frame1)
                    CCCommonUtilsForLua:setSpriteMaxSize(spr, 84)
                    layer:addChild(spr)
                end 

                local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(monsterName..".png")
                
                if nil ~= frame then
                    local spr = cc.Sprite:createWithSpriteFrame(frame)
                    CCCommonUtilsForLua:setSpriteMaxSize(spr, 80)
                    
                    layer:addChild(spr)
                 --  FactionMassWarHeadCell:create(iconStr,uid,picVer,picfraId)
                   
                end

                layer:setPosition(ccp(38,0))
                self.ui.m_teamHeadNode2:addChild(layer)
            
        else 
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
        end 
      
    elseif self.m_battlType == 3 then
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

function SkyCampWarCell:updateTime()
    if self.isMoveTag then 
      local pox = self:getMoveTagPos()

      if pox.x == -1 and pox.y == -1 then 
        self:closeSchedule()
        return
      end 
      local temp = string.join("", tostring(pox.x), ",", tostring(pox.y))
      self.ui.m_teamTargetPosTxt1:setString(temp)
    end 
end 

function SkyCampWarCell:closeSchedule()
    if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end 

function SkyCampWarCell:showUpdateTime()
    local massInfo = self.massInfo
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

    if self.isMoveTag then 
        local pox = self:getMoveTagPos()
  
        local temp = string.join("", tostring(pox.x), ",", tostring(pox.y))
        self.ui.m_teamTargetPosTxt1:setString(temp)
    end 
end

function SkyCampWarCell:createHFHeadImgNode(node, uid, picVer, size)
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

function SkyCampWarCell:createAttackPic(baseNode)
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




function SkyCampWarCell:createTargetPic(massInfo)
    local iconStr = massInfo.m_targetPic
    local uid = massInfo.m_targetUid
    local picVer = massInfo.m_targetPicVer
    if iconStr == "" or iconStr=="0" then
        iconStr = "g044";
    end
    -- iconStr.append(".png");
    local pic = CCLoadSprite:createSprite(iconStr..".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 94)
    
    return pic
end

function SkyCampWarCell:getCityTargerPicAndName()
     

    local picName = ""
    local scale = 1

    if  self.isMoveTag then 
        picName = "ICON_ranking_bdzl"
    else 

      
        picName = SkyBattlefieldController:getbuildPicName(tonumber(self.massInfo.m_targetType),self.warInfo.option_build_id)
       
        
    end
   
    
    return picName..".png"
   -- local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic..".png")
end 

--这里后续时装
function SkyCampWarCell:getAttackAllianceName()
    return ""
end 

function SkyCampWarCell:getTargetAllianceName()
    return ""
end 
function SkyCampWarCell:onEnter()
    
end

function SkyCampWarCell:onExit()
    self:closeSchedule()
end


return SkyCampWarCell