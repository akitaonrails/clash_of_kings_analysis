local HolyTroopInfoView = class("HolyTroopInfoView", cc.Layer)
local TOTAL_BUTTON_NUM = 3
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30

local maxDeclareWarNum = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_camp_declare_war","k1"))

function HolyTroopInfoView:create(param, closeCallback)
    local view = HolyTroopInfoView.new(param, closeCallback)
    Drequire("game.holyland.ui.HolyTroopInfoView_ui"):create(view, 1)
    if view:initView() then return view end
end

function HolyTroopInfoView:ctor(param, closeCallback)
    self.nodeId = param.nodeId
    self.m_param = param
    self.closeCallback = closeCallback
    self.dataCtrl = HolyLandController:getInstance()
end

function HolyTroopInfoView:initView()
    --self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    --registerTouchHandler(self)
    --self:call("setModelLayerOpacity", 0)
   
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
	touchLayer:setSwallowsTouches(true)

    --local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    --if not marchInfo then return false end
    
    --self.marchInfo = marchInfo
    -- 可否能援助
    self.canReplenishTroops = true  


    self:refreshView()

    return true
end

function HolyTroopInfoView:setButtonCount(count)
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

function HolyTroopInfoView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function HolyTroopInfoView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function HolyTroopInfoView:setButtonIcon(index, iconName,gray)
    local node = self.ui["m_node" .. index]
    local btnNode = self.ui["m_btnNode" .. index]
    local btn = btnNode:getChildByTag(BUTTON_TAG)
    node:setVisible(true)
    --CCCommonUtilsForLua:call("setButtonSprite", btn, "bnt_02.png")

    local sprite = CCLoadSprite:call("createScale9Sprite", "shengyu_zhujiemian_caozuodi.png")
    btn:setPreferredSize(cc.size(100, 100))
    sprite:setColor(cc.c3b(166, 166, 166))
    btn:setBackgroundSpriteForState(sprite, CCControlStateDisabled)

    local icon = CCLoadSprite:createSprite(iconName)
    icon:setTag(ICON_TAG)
    btnNode:addChild(icon)
    CCCommonUtilsForLua:setSpriteGray(icon, gray)
end

function HolyTroopInfoView:setCallBack(name, index, func, icon,gray)
    local function callback() func(self) end
    self:setButtonName(index, name)
    self:setButtonCallback(index, callback)
    self:setButtonIcon(index, icon,gray)
end

function HolyTroopInfoView:refreshView()
    -- local function setCallBack(name, index, func, icon)
    --     local function callback() func(self) end
    --     self:setButtonName(index, name)
    --     self:setButtonCallback(index, callback)
    --     self:setButtonIcon(index, icon)
    -- end

    -- local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    -- local playerInfo = GlobalData:call("getPlayerInfo")
    -- local mineUid = playerInfo:getProperty("uid")

    self.m_citySData = self.dataCtrl:getCitySDataById(self.nodeId)
    if not self.m_citySData then
        return
    end
    
    -- 马车类型
    if self.m_param.type then
         if self:checkCamp() then
             self:setButtonCount(2)
            self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
            self:setCallBack(getLang("108582"), 2, self.doAssemble, "shengyu_zhujiemian_icon_gongji.png",false)--集结
         else
             self:setButtonCount(1)
            self:setCallBack(getLang("115018"), 3, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
         end
       
        return
    end

    local lordData = self.dataCtrl:getLordData()
    -- 自己的城
    if lordData.user.nodeId == self.m_citySData.nodeId then
        self:setButtonCount(1)
        self:setCallBack(getLang("115018"), 3, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false) -- 查看
        return 
    end

    local isConnection = self:checkConnection() -- 是否相连
    self.m_isConnection = isConnection

    local declareWar = self:checkDeclareWar() -- 是否被宣战
    self.m_declareWar = declareWar

    local canMoveCity = self:checkCanMove() -- 是否可迁城
    self.m_canMoveCity = canMoveCity

     self.m_cd = false
    local subStage =  HolyLandController:getInstance():getCurSubStage()
    self.m_subStage = subStage
    if self:checkCamp() then
        local movecity_title = getLang("108535")
        if lordData.user.moveCdTime and lordData.user.state == NB_BATTLE_USER_STATE.none then
            local deltaTime = math.floor(lordData.user.moveCdTime/1000 - getTimeStamp() )
            if deltaTime > 0 then
                self.m_cd = true
                movecity_title = format_time(deltaTime)
            end
        end
        if declareWar then
            self:setButtonCount()
            self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
            self:setCallBack(movecity_title, 2, self.moveCity, "shengyu_zhujiemian_icon_qiancheng.png",false)--迁城 
            self:setCallBack(getLang("102530"), 3, self.doSupport, "shengyu_zhujiemian_icon_yuanzhu.png",false)--援助
        else
            self:setButtonCount()
            self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
            self:setCallBack(movecity_title, 2, self.moveCity, "shengyu_zhujiemian_icon_qiancheng.png",false)--迁城 
        end
       
    else
        -- 不是自己阵营的出生地 只显示查看
        if HolyLandController:getInstance():getConfigModel():isRespawnNode(self.nodeId) then
            self:setButtonCount(1)
            self:setCallBack(getLang("115018"), 3, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
        else
            if subStage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR then
                if self:isMyCampWangeWar() then
                    self:setButtonCount(2)
                    self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
                    self:setCallBack(getLang("108582"), 2, self.doAssemble, "shengyu_zhujiemian_icon_gongji.png",false)--集结
                else
                    self:setButtonCount(2)
                    self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
                    self:setCallBack(getLang("53107857"), 2, self.doWangeWar, "shengyu_zhujiemian_icon_xuanzhan.png",false)  --宣战
                end

            else
                if self:isMyCampWangeWar() then
                    local time = self:getEndTime()
                    local nowTime = getTimeStamp()
                    if nowTime < time then
                        self:setButtonCount(2)
                        self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
                        self:setCallBack(getLang("108582"), 2, self.doAssemble, "shengyu_zhujiemian_icon_gongji.png",false)--集结
                    else
                        self:setButtonCount(2)
                        self:setCallBack(getLang("115018"), 1, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
                        self:setCallBack(getLang("103600"), 2, self.doAttack, "shengyu_zhujiemian_icon_gongji.png",false)--出征
                    end
                else
                    self:setButtonCount(1)
                    self:setCallBack(getLang("115018"), 3, self.lookOver, "shengyu_zhujiemian_icon_chakan.png",false)--查看
                end
            end
        end
        
    end

   
end


-- 是否自己阵营的
function HolyTroopInfoView:checkCamp()
    local userData = self.dataCtrl:getLordData()
    if self.m_citySData.camp == userData.user.camp then
        return true
    end
    return false
end

-- 是否被自己阵营宣战
function HolyTroopInfoView:isMyCampWangeWar()
    local userData = self.dataCtrl:getLordData()
    local declareWar = string.split(self.m_citySData.declareWar, "|")
    for key, v in pairs(declareWar) do
        local d = string.split(v, ";")
        if userData.user.camp == tonumber(d[1]) then
            return true
        end
    end
    return false
end

-- 是否被宣战
function HolyTroopInfoView:checkDeclareWar()
    if self.m_citySData.declareWar == nil or self.m_citySData.declareWar == "" then
        return false
    end
    return true
end

-- 是否相连
function HolyTroopInfoView:checkConnection()
    local userData = self.dataCtrl:getLordData()
    local targetNode = self.m_param.targetNode or self.m_citySData.nodeId
    return HolyLandController.getInstance():checkConnection(userData.user.nodeId, targetNode)
end

-- 是否可以移动
function HolyTroopInfoView:checkCanMove()
    local isCanMove = false
    local userData = self.dataCtrl:getLordData()
    -- 自己阵营的 相连的 没有被宣战的
    if self:checkCamp() and self.m_isConnection and not self.m_declareWar then
        isCanMove = true
    end
    return isCanMove
end

-- 是否可宣战
function HolyTroopInfoView:checkCanWangeWar()
    local isSelfCamp = self:checkCamp()
    if not isSelfCamp and self.m_isConnection then
        return true
    end
    return false
end


function HolyTroopInfoView:update(dt)
    if self.m_cd == nil or self.m_cd == false then
        return
    end
    local gray = false
    local userData = self.dataCtrl:getLordData()
    if userData.user.moveCdTime and userData.user.state == NB_BATTLE_USER_STATE.none then
        local movecity_title = getLang("108535")
        local deltaTime = math.floor(userData.user.moveCdTime/1000 - getTimeStamp() )
        if deltaTime > 0 then
            gray = true
             movecity_title = format_time(deltaTime)
        else
            self.m_cd = false
        end
        self:setCallBack(movecity_title, 2, self.moveCity, "shengyu_zhujiemian_icon_qiancheng.png",gray)--迁城 
    end
  
end


function HolyTroopInfoView:onAddClick()
   
end

function HolyTroopInfoView:onEnter()
    gNotifierCenter:listen("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    gNotifierCenter:listen("req_goto_next_map_level", self.closeThis, self)
    self:update()
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1, false)
end

function HolyTroopInfoView:onExit()
    gNotifierCenter:ignore("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    gNotifierCenter:ignore("req_goto_next_map_level", self.closeThis, self)
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function HolyTroopInfoView:onUserMoveFinished(param)
     local userData = self.dataCtrl:getLordData()
    if param.uid == userData.user.uid then
         self.m_cd = true
    end
end

function HolyTroopInfoView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    dump(data,"@@ HolyTroopInfoView")

   
    self:refreshView()
end
-- 查看
function HolyTroopInfoView:lookOver()
    local cityServerData = HolyLandController:getInstance():getCityDetail()
    --if cityServerData and cityServerData.info.nodeId == self.m_citySData.nodeId then
    if self.m_param.type then
        local view = Drequire("game.holyland.ui.HolyLandArmyDetail"):create(self.m_param)
        PopupViewController:addPopupView(view) 
    else
        local view = Drequire("game.holyland.ui.HolyLandArmyDetail"):create(cityServerData)
        PopupViewController:addPopupView(view) 
    end
        
    --end
    self:closeThis()
end

-- 迁城
function HolyTroopInfoView:moveCity()
    if self.m_subStage <  NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107854"))    -- 此阶段不可迁城
        return
    end

    local userData = self.dataCtrl:getLordData()
    local connect = HolyLandController:getInstance():getConfigModel():findNodeBetween(userData.user.nodeId,self.nodeId)
    if not connect then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107822"))    -- 请迁移到相连的城市
        return
    end
    
    local ownCityS = self.dataCtrl:getCitySDataById(userData.user.nodeId)
    if ownCityS and ownCityS.declareWar ~= nil and ownCityS.declareWar ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107855"))    -- 你的城已经被宣战、不能迁城
        return
    end

    if self.m_citySData.declareWar ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107856"))    -- 该城已经被宣战、不能迁城
        return
    end

    if userData.user.state == 1 or  userData.user.state == 2 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107877"))    -- 领主迁城中
        return 
    end
    
    if userData.user.moveCdTime then
        local deltaTime = getTimeStamp() - userData.user.moveCdTime/1000
        if deltaTime < 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107913"))    -- 迁城冷却中
            return
        end
    end

    local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(self.m_citySData.nodeId)
    local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
    local cityDetail = HolyLandController.getInstance():getCityDetail()
    local isRespawnNode = HolyLandController:getInstance():getConfigModel():isRespawnNode(self.nodeId) 
    if not isRespawnNode and cityDetail and cityDetail.info.userNum >= buildingConfig.userMax then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107919"))    -- 城市容量已达上限
        return
    end

    HolyLandController:getInstance():getCmdManager():reqMoveCity(self.m_citySData.nodeId, connect)
    self:closeThis()
end

-- 宣战
function HolyTroopInfoView:doWangeWar()
    local userData = HolyLandController:getInstance():getLordData()
	if userData.user.kingdomGroup >= 2 then
         CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107819"))
        return
    end
    if self:isMyCampWangeWar() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107894"))
        return
    end

    if HolyLandController:getInstance():getConfigModel():isRespawnNode(self.m_citySData.nodeId) then
         CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107818"))
        return
    end

    local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(self.nodeId)

    local connect = false
    for _,neighbour in pairs(cityConfig.connections) do
        if HolyLandController:getInstance():getConfigModel():isOwnNode(neighbour) then
            connect = true
            break
        end
    end
    if not connect then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107869"))
        return
    end
   

    local stateInfo = self.dataCtrl:getStateInfo()
    if not stateInfo.canDeclareWar then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107819"))    -- 没有宣战权限
        return
    end

    HolyLandController:getInstance():getCmdManager():reqGetDeclareWarTimes(function(declareWarNum)
        if declareWarNum < 0 then
            print("declare war error")
        elseif declareWarNum < maxDeclareWarNum then
            self:realDeclareWar(declareWarNum)
        else
            LuaController:flyHint("", "", getLang("53108114")) -- 53108114=宣战次数已用完。
        end
    end)
end

function HolyTroopInfoView:realDeclareWar(declareWarNum)
    local declareWarNodeId = self.m_citySData.nodeId
    local text = getLang("53107820")    -- 确定要宣战此城池吗
    local remainingTimes = getLang("53108018", maxDeclareWarNum - declareWarNum, maxDeclareWarNum) -- 本轮剩余宣战次数：{0}/{1}
    text = string.format("%s\n%s", text, remainingTimes)
    local function confirmFunc()
        HolyLandController:getInstance():getCmdManager():reqDeclareWar(declareWarNodeId)
    end
    local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)

    self:closeThis()

end

-- 集结
function HolyTroopInfoView:doAssemble()

    if not self:checkConnection() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107822"))
        return
    end

    local time = self:getEndTime()
    local nowTime = getTimeStamp()

     -- 集结
    if nowTime < time then
        local targetNode = self.m_param.targetNode or self.m_citySData.nodeId
        local data = {
            assmebllNodeId = targetNode,
            marchOutType = 1,-- 攻击
        }
        local view = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
        PopupViewController:addPopupView(view)
            
    else
        local data = {
            attactNodeId = self.m_citySData.nodeId,
            marchOutType = 1,-- 攻击
        }
        local view = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
        PopupViewController:addPopupView(view)
    end
    self:closeThis()
end

-- 攻打
function HolyTroopInfoView:doAttack()
    local endTime = self:getEndTime()
	local battleTime = endTime + tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k8")) * 60
     local nowTime = getTimeStamp()
    if nowTime > battleTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107931"))
        return
    end

    local userData = self.dataCtrl:getLordData()
    if tonumber(userData.user.camp) == tonumber(self.m_citySData.camp) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107895"))
        return
    end
        
    if not self:checkConnection() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107822"))
        return
    end
  
    local data = {
        attactNodeId = self.m_citySData.nodeId,
        marchOutType = 1,-- 攻击
    }
    local view = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
    PopupViewController:addPopupView(view)
    
    self:closeThis()
end

-- 支援
function HolyTroopInfoView:doSupport()
    if not self:checkConnection() then
        CCCommonUtilsForLua:call("flyText", getLang("53107822"))
        return
    end
    local data = {
        attactNodeId = self.m_citySData.nodeId,
        marchOutType = 2,-- 援助
    }
    local view = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
	PopupViewController:addPopupView(view)
    self:closeThis()
end

function HolyTroopInfoView:getEndTime()
    local time = 0
    local nowTime = getTimeStamp()
    --local declareWars = HolyLandController:getInstance():getOwnCarriagedata()
    local declareWars = HolyLandController:getInstance().m_declareWars
    -- local lordData = HolyLandController:getInstance():getLordData()
    if self.m_param.targetNode then
         local key = string.format("%d_%d", self.m_param.nodeId,self.m_param.targetNode)
        if declareWars[key] then
            time = declareWars[key].endTime
        end
    else
         for key, v in pairs(declareWars) do
            if tonumber(v.targetId) == tonumber(self.m_citySData.nodeId) then
                time = v.endTime
                break;
            end
        end
    end
   
   
    -- 集结
    return time
end

function HolyTroopInfoView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_btn1, x, y) 
        or isTouchInside(self.ui.m_btn2, x, y) 
        or isTouchInside(self.ui.m_btn3, x, y) then
        return false
    end

    return true
end

function HolyTroopInfoView:onTouchEnded(x, y)
    -- if isTouchInside(self.ui.m_infoBG, x, y) then
       
    -- end
     self:closeThis() 
end

function HolyTroopInfoView:closeThis()
    -- if self.isClosing then return end
    -- self.isClosing = true
    if self.closeCallback then self.closeCallback() end
    self:removeFromParent()
end

return HolyTroopInfoView
