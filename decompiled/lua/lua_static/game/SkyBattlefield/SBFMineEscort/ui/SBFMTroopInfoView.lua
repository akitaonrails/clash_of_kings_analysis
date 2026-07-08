local SBFMTroopInfoView = class("SBFMTroopInfoView", PopupBaseView)

SBFMTroopInfoViewController = SBFMTroopInfoViewController or {}
ccb["SBFMTroopInfoViewController"] = SBFMTroopInfoViewController

local TOTAL_BUTTON_NUM = 5
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

function SBFMTroopInfoView:create(uuid)
    local view = SBFMTroopInfoView.new(uuid)
    Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMTroopInfoView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFMTroopInfoView:ctor(uuid)
    self.uuid = uuid
    self.btnCnt = 0
    self.saveMarchId = ""
    self.dataCtrl = SBFMController.getInstance()
end

function SBFMTroopInfoView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)

    self.aniManager = ccb["SBFMTroopInfoViewController"]["mAnimationManager"]
   
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then return false end
    
    self.marchInfo = marchInfo
    -- 可否能援助
    self.canReplenishTroops = true  

    -- if self.marchInfo:isDarts() then
    --     if self.marchInfo.type == 3 then 
    --         self.ui.nodeccb:setPositionY(100)
    --     end 
    -- end 
    self.ui.m_addNode:setVisible(false)

    local name = ""
    if self.marchInfo:isDarts() then
        self.ui.m_addNode:setVisible(true)
        if self.marchInfo.type == 3 then 
            -- local pos = self.marchInfo.startPoint;
            local  name1 ,name2 = SkyBattlefieldController.getInstance():getCampName(self.marchInfo.campId)
            name = getLang("52661263",name1,name2)
        else 
            local  name1 ,name2 = SkyBattlefieldController.getInstance():getCampName(self.marchInfo.campId)

            if self.marchInfo.indexNum > 0 then 
                name  = getLang("152241",name1,  getLang("52661123")..self.marchInfo.indexNum)   
            else 
                name  = getLang("152241",name1,  getLang("52661123"))
            end  
        end 
    else 
        name = self.marchInfo.ownerInfo.name
    end 
    self.ui.m_nameAndAlliance:setString(name)

    if self.marchInfo and self.marchInfo.type == 3 then 
        self.ui.m_addNode:setPositionY(-168)
    else
        self.ui.m_addNode:setPositionY(-198)
    end

    if marchInfo:isDarts() then
        self.ui.m_addNode:setVisible(true)
      --  self.ui.m_tilePoint:setVisible(false)
        if self.marchInfo.type == 3 then 
           if self.marchInfo:isBuild() then 
          --  self.ui.m_tilePoint:setString(getLang("可抢夺"))
            self.ui.m_tilePoint:setString("可抢夺")
           else 
            local state =  (self.marchInfo.m_state ==  2) and getLang("138323") or getLang("52527228")
            self.ui.m_tilePoint:setString(state)
           end 
        else 
            local state =  (self.marchInfo.m_state ==  2) and getLang("138323") or getLang("41576052")
             self.ui.m_tilePoint:setString(state)
        end 
           
        -- else 
          
        -- end 
       
    elseif marchInfo:isBack() then
        self.ui.m_tilePoint:setString(getLang("108572"))
    else
        self.ui.m_tilePoint:setString(getLang("108562"))
    end

    self:refreshView()

    return true
end

function SBFMTroopInfoView:setButtonCount(count)
    self.btnCnt = count

    local index = 1
    while index <= TOTAL_BUTTON_NUM do
        local btnNode = self.ui["m_btnNode" .. index]
        if btnNode then
            btnNode:removeChildByTag(ICON_TAG)
            btnNode:removeChildByTag(BUTTON_TAG)
            btnNode:removeChildByTag(ICON_DEL_TAG)
            index = index + 1
        end
    end

    for index = 1, TOTAL_BUTTON_NUM do
        local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
        btn:setTag(BUTTON_TAG)
        -- btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setTouchPriority(3) 

        local node = self.ui["m_node" .. index]
        node:setVisible(false)

        local btnNode = self.ui["m_btnNode" .. index]
        if btnNode then
            btnNode:addChild(btn)
        end
    end
end

function SBFMTroopInfoView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function SBFMTroopInfoView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function SBFMTroopInfoView:setButtonIcon(index, iconName)
    local node = self.ui["m_node" .. index]
    local btnNode = self.ui["m_btnNode" .. index]
    local btn = btnNode:getChildByTag(BUTTON_TAG)
    node:setVisible(true)
    CCCommonUtilsForLua:call("setButtonSprite", btn, "bnt_02.png")

    local sprite = CCLoadSprite:call("createScale9Sprite", "bnt_02.png")
    btn:setPreferredSize(cc.size(100, 100))
    sprite:setColor(cc.c3b(166, 166, 166))
    btn:setBackgroundSpriteForState(sprite, CCControlStateDisabled)

    local icon = CCLoadSprite:createSprite(iconName)
    icon:setTag(ICON_TAG)
    btnNode:addChild(icon)
end

function SBFMTroopInfoView:refreshView()
    local function setCallBack(name, index, func, icon)
        local function callback() func(self) end
        self:setButtonName(index, name)
        self:setButtonCallback(index, callback)
        self:setButtonIcon(index, icon)
    end

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local myCampId =   SkyBattlefieldController.getInstance().myCampId
    --刷新一下ownerType
    marchInfo:setOwnerType(mineUid, myCampId)
    --自己
    local isLader =   SkyBattlefieldController.getInstance():isbattlefieldOfficialAndLeader() 
    -- 是否可集结
    local canAssemble = SkyBattlefieldController.getInstance():checkCampAssemble()
    
    -- end 
    if marchInfo.ownerType == PlayerType.PlayerSelf then    
        --马车
        if marchInfo:isDarts() then
            if self.canReplenishTroops then
                local count = canAssemble and 4 or 3
                self:setButtonCount(count)
                setCallBack(getLang("9711735"), 1, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("108728"), 3, self.assist, "tile_pop_icon9.png")
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
                if canAssemble then
                    setCallBack(getLang("80000263"), 4, self.assemble, "tile_pop_icon50.png")
                end
            else
                self:setButtonCount(2)
                setCallBack(getLang("9711735"), 3, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
            end  
           
        --接镖也不能召回
        elseif marchInfo:isBack() or marchInfo:isReceive() then
            self:setButtonCount(2)
            setCallBack(getLang("41576037"), 1, self.troop, "tile_pop_icon5.png")
            setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")
        else
            if ( marchInfo.team  and marchInfo.team ~= "") then  --这是一个集结队列     
                if marchInfo.team ==  marchInfo.uuid then  --队长
                    self:setButtonCount(3)
                    setCallBack(getLang("41576037"), 2, self.troop, "tile_pop_icon5.png")
                    setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")
                    setCallBack(getLang("115191"), 1, self.reTeamCall, "tile_pop_icon16.png")
                else 
                    --队员
                    self:setButtonCount(1)
                    setCallBack(getLang("41576037"), 1, self.troop, "tile_pop_icon5.png")
                   -- setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")
                    --setCallBack(getLang("108556"), 1, self.recall, "tile_pop_icon6.png")
                end 
              
            else
                -- body
                self:setButtonCount(3)
                setCallBack(getLang("41576037"), 2, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")
                setCallBack(getLang("108556"), 1, self.recall, "tile_pop_icon6.png")
            end 
         
        end
    elseif marchInfo.ownerType == PlayerType.PlayerAlliance then
        if marchInfo:isDarts() then
            if self.canReplenishTroops then
                local count = canAssemble and 4 or 3
                self:setButtonCount(count)
                if canAssemble then 
                    setCallBack(getLang("80000263"), 4, self.assemble, "tile_pop_icon50.png")
                end 
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
                setCallBack(getLang("9711735"), 1, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("108728"), 3, self.assist, "tile_pop_icon9.png")
            else
                self:setButtonCount(2)
                setCallBack(getLang("9711735"), 3, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
            end
           
            -- setCallBack(getLang("41576040"), 3, self.assist, "tile_pop_icon9.png")
        else
            self:setButtonCount(0)
        end
    else
        --镖车
        if marchInfo:isDarts() then
            if self.canReplenishTroops then
                local count = canAssemble and 4 or 3
                self:setButtonCount(count)
                if canAssemble then 
                    setCallBack(getLang("80000263"), 4, self.assemble, "tile_pop_icon50.png")
                end
                setCallBack(getLang("9711735"), 1, self.troop, "tile_pop_icon5.png")
                setCallBack(getLang("41576039"), 3, self.attack, "tile_pop_icon4.png")
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
            else
                self:setButtonCount(2)
                setCallBack(getLang("9711735"), 3, self.troop, "tile_pop_icon5.png")
                --setCallBack(getLang("41576039"), 3, self.attack, "tile_pop_icon4.png")
                setCallBack(getLang("115331"), 2, self.clickDetail, "tile_pop_icon11.png")
            end
        else
            self:setButtonCount(0)
        end
    end
end

function SBFMTroopInfoView:update(dt)
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
   
    local now = WorldController:call("getTime")
    local remainTime = marchInfo.endTime - now
    if remainTime <= 0 then 
        self:closeThis()
        return
    end

    if marchInfo.ownerType == PlayerType.PlayerSelf  then
        local pointStr = getLang("108740", tostring(math.floor(marchInfo.endPoint.x)), tostring(math.floor(marchInfo.endPoint.y)))
        self.ui.m_pointLabel:setString(pointStr)
    else 

        if marchInfo:isDarts() and  marchInfo.type == 3 then 
            if marchInfo:isBuild() then 
                local pointStr = getLang("108740", tostring(math.floor(marchInfo.startPoint.x)), tostring(math.floor(marchInfo.startPoint.y)))
                self.ui.m_pointLabel:setString(pointStr)
            else 
                local x , y  = marchInfo:getLocation()

                if x and y then 
                 local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                 local pointStr = getLang("108740", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
                 self.ui.m_pointLabel:setString(pointStr)
                else
                    self.ui.m_pointLabel:setString("")
                end 
            end 
        else 
            self.ui.m_pointLabel:setString(format_time_q(remainTime / 1000))
        end 
       
    end
end

function SBFMTroopInfoView:clickDetail()
	-- 详情

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    local data = {}
    data = marchInfo
    SkyBattlefieldController.getInstance():openSkyWarInfoView(2,data)
    self:closeThis()
end

function SBFMTroopInfoView:onAddClick()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    local x , y  = marchInfo:getLocation()
    if x and y then 
        local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
        SBFEController.getInstance():ChatShare(point)
    end
end

function SBFMTroopInfoView:onEnter()
    -- if self.saveMarchId and self.saveMarchId ~= "" then
    --     self.dataCtrl.followMarchId = self.saveMarchId
    -- end
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    if self.marchInfo:isDarts() then
        SBFMController.getInstance():CaravanDetailTroop(self.marchInfo.uuid)
    end

    self:update()
    self:playShowAni()
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1, false)
end

function SBFMTroopInfoView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self.dataCtrl.followMarchId = ""
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function SBFMTroopInfoView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    dump(data,"@@ SBFMTroopInfoView")

    self.data = data
    if not SkyBattlefieldController.getInstance():checkBuidId(self.marchInfo.configId) then
        return 
    end
    local uidList = string.split(data.ownerList,";")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_uid = playerInfo:getProperty("uid")
    for key, v in pairs(uidList) do
        if v == info_uid  then
            self.canReplenishTroops = false
            break
        end
    end
    self:refreshView()
end

function SBFMTroopInfoView:playShowAni()
    local aniName = "FadeIn"
    if self.btnCnt == 3 or self.btnCnt == 5 then
        aniName = "FadeIn5"
    elseif self.btnCnt == 4 then
        aniName = "FadeIn4"
    elseif self.btnCnt == 2 then
        aniName = "FadeIn2"
    end

    self.aniManager:runAnimationsForSequenceNamed(aniName)
end

function SBFMTroopInfoView:information()
    self:closeThis()
    self.dataCtrl:showPopView()
end

function SBFMTroopInfoView:pushPop()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis()
        return
    end

    if marchInfo:isDarts() and marchInfo.ownerType ~= PlayerType.PlayerSelf then
        self:retain()
        PopupViewController:call("removePopupView", self, false)
        PopupViewController:call("pushPop", self, true)
        self:release()
    else
        self:closeThis()
    end
end

function SBFMTroopInfoView:troop()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
    self:closeThis()

 --   local uuid = marchInfo:isDarts() and marchInfo.escortUuid or marchInfo.uuid
    local uuid =  marchInfo.uuid
    local rewardT = {}
    -- if marchInfo.rewardId and marchInfo.rewardId ~= "" then
    --     table.insert(rewardT, marchInfo.rewardId)
    -- end
    -- if marchInfo.luckyReward then
    --     table.insert(rewardT, marchInfo.luckyReward)
    -- end

    local camelUuid = marchInfo:isDarts() and marchInfo.uuid or ""
    marchInfo.ownerInfo.teamId = marchInfo.teamId
    if marchInfo:isDarts() then 
        local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMDartsDetailView"):create(marchInfo.ownerInfo, camelUuid, uuid, rewardT, marchInfo.baseRate,marchInfo:isDarts())
        PopupViewController:addPopupView(view)
    else 
        local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMDetailView"):create(marchInfo.ownerInfo, camelUuid, uuid, rewardT, marchInfo.baseRate,marchInfo:isDarts())
        PopupViewController:addPopupView(view)
    end 
   
end

function SBFMTroopInfoView:attack()

    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
        self:closeThis() 
        return 
    end

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
    if marchInfo:isDarts() and marchInfo:isProtect()   then 
        local myCampId =   SkyBattlefieldController.getInstance().myCampId
        local curCampId = SkyBattlefieldController.getInstance():getMarchCampId(marchInfo)

        if myCampId ~= curCampId then 
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661105"))
            self:closeThis() 
            return
        end 
      
    end 
    local function doAttack()
        self:closeThis() 
        local view = Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(-170, marchInfo.uuid, "SBFM_COMMERCIAL_ATTACK")
        PopupViewController:addPopupInView(view)
        self.dataCtrl:getMarchTime(marchInfo.uuid)
    end
  
        -- 战争守护期间劫镖，弹窗提醒破罩，同攻击城堡
        local warningTips = ToolController:call("getBeforeBattleWarning")
        if warningTips ~= "" then
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doAttack))
        else
            doAttack()
        end
        return
 
  
end

function SBFMTroopInfoView:assist()

    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
        self:closeThis() 
        return 
    end
    
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis()
        return
    end
      
    local function doAttack()
        self:closeThis()
        --发镖车uuid 因为可能没有护卫队伍
        local uuid = marchInfo.uuid
        local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMAssistView"):create(uuid, marchInfo.currCampId)
        PopupViewController:addPopupView(view)
    end 
     -- 战争守护期间劫镖，弹窗提醒破罩，同攻击城堡
     local warningTips = ToolController:call("getBeforeBattleWarning")
     if warningTips ~= "" then
         YesNoDialog:call("show", warningTips, cc.CallFunc:create(doAttack))
     else
         doAttack()
     end
   
end

function SBFMTroopInfoView:accelerate()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end

    

    local startTime = GlobalData:call("changeTime", marchInfo.startTime / 1000)
    local endTime = GlobalData:call("changeTime", marchInfo.endTime / 1000)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("UseCDToolView"), "name")
    dict:setObject(CCString:create(marchInfo.uuid), "uuid")
    dict:setObject(CCString:create("-3"), "qid")
    dict:setObject(CCString:create("1"), "timeFlag")
    dict:setObject(CCString:create(tostring(startTime)), "startTime")
    dict:setObject(CCString:create(tostring(endTime)), "endTime")
    LuaController:call("openPopViewInLua", dict) 

    self:closeThis()
end

function SBFMTroopInfoView:assemble()
     
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
        self:closeThis() 
        return 
    end
    
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis()
        return
    end
   
    if marchInfo:isDarts() and marchInfo:isProtect()   then 

        local myCampId =   SkyBattlefieldController.getInstance().myCampId
        local curCampId = SkyBattlefieldController.getInstance():getMarchCampId(marchInfo)

        if myCampId ~= curCampId then 
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661105"))
            self:closeThis() 
            return
        end 
      
    end 

    local function doAttack()
        self:closeThis()
        --发镖车uuid 因为可能没有护卫队伍
        local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyAssembleView"):create(0,marchInfo)
        PopupViewController:addPopupView(view)
    
    end 
     -- 战争守护期间劫镖，弹窗提醒破罩，同攻击城堡
     local warningTips = ToolController:call("getBeforeBattleWarning")
     if warningTips ~= "" then
         YesNoDialog:call("show", warningTips, cc.CallFunc:create(doAttack))
     else
         doAttack()
     end 
end 


function SBFMTroopInfoView:reTeamCall()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
   
    local function confirm()
        local marchUuid =  marchInfo.uuid
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "uuid")
        -- SBFMController.getInstance():recall(marchUuid)
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_SKYMINEESCORT_TEAM_CANCEL, dict)
        PopupViewController:addPopupInView(view)

        self:closeThis()
    end

    if marchInfo:isDarts() then
        YesNoDialog:show(getLang("41576180"), confirm)
    else
        confirm()
    end


end

function SBFMTroopInfoView:jieSanTeam()
    --检查通过

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if marchInfo then 
        local campWarCtl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
        campWarCtl:reqSkyCampWarCancel(marchInfo.teamId,true)
    end 
   
end 
function SBFMTroopInfoView:recall()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
   
    local function confirm()
        local marchUuid =  marchInfo.uuid
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "uuid")
        -- SBFMController.getInstance():recall(marchUuid)
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_SKYMINEESCORT_CANCEL, dict)
        PopupViewController:addPopupInView(view)

        self:closeThis()
    end

    if marchInfo:isDarts() then
        YesNoDialog:show(getLang("41576180"), confirm)
    else
        confirm()
    end


end

function SBFMTroopInfoView:scout()


    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end

    self.dataCtrl:scout(nil, marchInfo.uuid, marchInfo.ownerInfo.name)
end

function SBFMTroopInfoView:onTouchBegan(x, y)
    if isTouchInside(self.m_btn1, x, y) 
        or isTouchInside(self.m_btn2, x, y) 
        or isTouchInside(self.m_btn3, x, y) then
        return false
    end

    return true
end

function SBFMTroopInfoView:onTouchEnded(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_WORLD then return end
    if isTouchInside(self.ui.m_infoBG, x, y) then
        local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
        if marchInfo then
            self.dataCtrl.followMarchId = ""
            WorldMapView:call("gotoTilePoint", ccp(marchInfo.endPoint.x, marchInfo.endPoint.y))
        end
    end
    self:closeThis()
end

function SBFMTroopInfoView:closeThis()
    if self.isClosing then return end
    self.isClosing = true

    local function compelte()
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId == SCENE_ID_WORLD then 
            local world = WorldMapView:call("instance")
            world:call("removeTouchEffect")
        end
        self:call("closeSelf")
    end
    self.aniManager:setAnimationCompletedCallback(compelte)

    local aniName = "FadeOut"
    if self.btnCnt == 3 or self.btnCnt == 5 then
        aniName = "FadeOut5"
    elseif self.btnCnt == 2 then
        aniName = "FadeOut2"
    elseif self.btnCnt == 4 then
        aniName = "FadeOut4"
    end
    
    self.aniManager:runAnimationsForSequenceNamed(aniName)
end

return SBFMTroopInfoView
