--boss(伊欧德)来袭界面数据处理
local BossAttackCtl = class("BossAttackCtl")
local _BossAttackInstance = nil
function BossAttackCtl.getInstance()
    if  _BossAttackInstance == nil then
        _BossAttackInstance = BossAttackCtl.new()
    end
    return _BossAttackInstance
end


function BossAttackCtl:ctor()
    self.actId = "57681"
    self.isCanPop = true
end
function BossAttackCtl:getData()
   return self.data
end
function BossAttackCtl:setStartGuide(guideId)
    self.startGuideId = guideId
end
function BossAttackCtl:startYieldBossEvent()
    if not self:checkOpen()then
        return
    end
    if not self.startGuideId or self.startGuideId == "" then
        return
    end
    local function start()
        PopupViewController:call("removeAllPopupView")
        self.startGuideId = ""
    end
    DataController.TimeEventController:addTimeListener({
        key = "EODEventStartGuide",
        time = getTimeStamp() + 1.5,
        _callBack = start,
    })
   
    
end
function BossAttackCtl:reqData(callBack)
    utils.requestServer( 'eightanniversary_boss.data', 
        {}, nil, function ( tbl )
        --dump(tbl,"BossAttackCtl:reqData----")
        
        self:parseData(tbl)
        if callBack then
            callBack(tbl)
        end
    end ,nil)
end
function BossAttackCtl:parseData(tbl)
    self.data = tbl
    
    if tbl.rewardArray then
        self.data.awards = {}
        for i,v in ipairs(tbl.rewardArray ) do
            local data = {reward = v.rewardId,index = i ,target = tonumber(v.score),gained = v.isReceived == "1"}
            table.insert( self.data.awards,data)
        end
    end
end

function BossAttackCtl:reqReward(score,index)
    utils.requestServer( 'eightanniversary_boss.receive', 
        {{"score",CCInteger:create(score)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArray) then
            createTableFlyReward(tbl.rewardArray)
        end 
        if  self.data.awards[index] then
            self.data.awards[index].gained = true
        end
    end ,nil)
end

--boss行军数据
function BossAttackCtl:checkBossMarch(isInWorld)
    if not self:checkOpen()then
        self:tryDestroyIcon()
        return
    end
    if not isInWorld then
        self:clearBossMarch()
        return
    end
    if isInWorld and not self.isCreateIcon then
        self:tryCreateIcon()
        self.isCreateIcon = true
    end
    self:reqData(function (tbl)
        self:handelBossMarch()
    end)
    
end
function BossAttackCtl:handelBossMarch(isPopTip)
    if table.isNilOrEmpty(self.data) then
        return false
    end
    if not self:isBossExit(self.data) then
        if isPopTip then
           CCCommonUtilsForLua:call("flyHint", "", "", getLang("176024"))
        end
        return false
    end
    if self:isBossDead(self.data) then
        self:clearBossMarch()
    elseif not self.bossMarch then
        --创建boss行军
        self.bossMarch = Drequire("game.activity.BossAttack.BossAttackBossMarch"):create()
    else
        self.bossMarch:refreshBlood(self.data.curHP)
    end
    return true
end
function BossAttackCtl:isBossExit()
    return tonumber(self.data.bossId) > 0
end
--血量更新
function BossAttackCtl:pushBossDetialInfo(tbl)
    local data = self:getData()
    if not data then
        return
    end
    data.curHP = tonumber(tbl.curHP)
    if self:isBossDead(data) then
        self:clearBossMarch()
        return
    end
    if self.bossMarch then
        self.bossMarch:refreshBlood(data.curHP)
    end
end

function BossAttackCtl:getDistance(curIndex,targetIndex)
    local curTileP = WorldController:call("getPointByIndex", tonumber(curIndex))
    local targetTileP = WorldController:call("getPointByIndex", tonumber(targetIndex))
    local curP = WorldController:call("getViewPointByTilePoint", curTileP)
    local targetP = WorldController:call("getViewPointByTilePoint", targetTileP)
    return ccpDistance(curP,targetP)
end

function BossAttackCtl:addBossSpine(bossId,parent,isUI,isDead)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local jsonName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "monster_update")
    local atlasName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "atlas")
    local aniname = isDead and "sw" or "dj"
    local isloop = isDead and false or true
    
    local ani = Utils.createSpine( jsonName,aniname)
    if ani then
        parent:addChild(ani)
    else
        --默认
        ani = IFSkeletonAnimation:call("create", "Spine/World/rm.json","World/World_3.atlas")
        if ani then 
            ani:setToSetupPose()
            ani:setAnimation(0, aniname, isloop) --初始状态都是待机
            parent:addChild(ani)
        end
    end
    if isUI ~= nil then
        local scalePara = isUI and "para2" or "para1"
        local scale =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, scalePara)
        if scale ~= "" then
            ani:setScale(tonumber(scale))
        end
    end
    return ani
end
--入口icon------------------------------------------------


function BossAttackCtl:getIconConfig()
    return { iconName = "game.activity.BossAttack.BossAttackIcon", iconType = 5, order = 2 }
 end

function BossAttackCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function BossAttackCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end


function BossAttackCtl:checkOpen(isPopTip)
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("eight_anniversary_boss_on")  then 
        if isPopTip then
           CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        end
        return false 
    end
    local actObj = ActivityController:call("getActObj",  self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
            return true
        end
        if now >= endTime and isPopTip then
           
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("105801"))
            return false
        end
    end
    return false
end

function BossAttackCtl:showPopview()
    if not self:checkOpen(true) then
        return
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    local function callBack()
        self:getCurMarchViewPoint(self.data)
        if not self:handelBossMarch(true) then
            return 
        end
        CCCommonUtilsForLua.jumpToTarget(11,tonumber(self.data.curPoint))
        local function showView()
            local view = Drequire("game.activity.BossAttack.BossAttackMainView"):create()
            PopupViewController:addPopupInView(view)
        end
        runTimeDelayFunc(scene, showView, 0.5)
    end
  
    if self.isCanPop then
        self.isCanPop = false
        self:reqData(callBack)
    end
    
    local function canPop()
        self.isCanPop = true
    end
    runTimeDelayFunc(scene, canPop, 0.1)
end
function BossAttackCtl:isBossDead(data)
    local curHP = tonumber(data.curHP or 0)
    return curHP <= 0
end
function BossAttackCtl:clearBossMarch()
    if self.bossMarch then
        self.bossMarch:clearMarch()
        self.bossMarch = nil
    end
end
function BossAttackCtl:getCurMarchViewPoint(data)
    local isMoveEnd = false
    if table.isNilOrEmpty(data) then
        return isMoveEnd
    end
    if tonumber(data.curHP or 0) <= 0 then
        
        return isMoveEnd
    end
    
    local now = WorldController:call("getTime")
    local startTime = tonumber(data.bornTime or 0)
    local allTime = tonumber(data.pathNeedTime or 0) 
    local t = (now - startTime) / allTime
    if t > 1 then
        isMoveEnd = true
        return isMoveEnd
    end
    t = math.min(t, 1)
    t = math.max(t, 0)
    local startTileP = WorldController:call("getPointByIndex", tonumber(data.bornPoint or 0))
    local endTileP = WorldController:call("getPointByIndex", tonumber(data.deadPoint or 0))
    local endPointMap = WorldController:call("getViewPointByTilePoint", endTileP)
    local startPointMap = WorldController:call("getViewPointByTilePoint", startTileP)
    local xMove = (endPointMap.x - startPointMap.x) * t
    local yMove = (endPointMap.y - startPointMap.y) * t
    local posX = startPointMap.x + xMove
    local posY = startPointMap.y + yMove
    
    local point  = WorldController:call("getTilePointByViewPoint", ccp(posX, posY))
    local curPIndex = WorldController:call("getIndexByPoint", point)
    local fixPoint = WorldController:call("getViewPointByTilePoint", point)
   
    data.curPoint = curPIndex
    return isMoveEnd,fixPoint
end

function BossAttackCtl:purge()
    _BossAttackInstance = nil
end
return BossAttackCtl
