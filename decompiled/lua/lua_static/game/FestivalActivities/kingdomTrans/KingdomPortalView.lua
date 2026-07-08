--开启传送门
local KingdomPortalView = class("KingdomPortalView", cc.Layer)

ccb["AnimationCCB"] = ccb["AnimationCCB"] or {}
function KingdomPortalView:create(activityId,nodeSize)
    local view = KingdomPortalView.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomPortalView_ui"):create(view,0,nodeSize)
    if view:initView(activityId) then
        return view
    end
end

function KingdomPortalView:initView(activityId)
    self.ctl = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance()
    self.actId = activityId
    self.ctl:reqData(self.actId)        
    self.animationManager = ccb["AnimationCCB"]["mAnimationManager"]
    self:addSpine()
    self.showFinishTime = 0
    return true
end

function KingdomPortalView:onEnter()
    registerScriptObserver(self,self.refreshView,"msg.KingdomPortalView.refresh")
    registerScriptObserver(self,self.updateState,"msg.KingdomPortalView.updateState")   
end

function KingdomPortalView:onExit()
    unregisterScriptObserver(self,"msg.KingdomPortalView.refresh")
    unregisterScriptObserver(self,"msg.KingdomPortalView.updateState")
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
    if self.rankEntry ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.rankEntry)
        self.rankEntry = nil
    end
end

function KingdomPortalView:updateState(dict)
    if nil == dict then
        return
    end
    local data = dictToLuaTable(dict)
    dump(data,"hxq KingdomPortalView:updateState data is ")
    if data.showFinishTime then
        self:updateTime()
        self.showFinishTime = (tonumber(data.showFinishTime) or 0)/1000
        if self.entry ~= nil then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end    
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))
    end
end

function KingdomPortalView:updateTime(dt)
    local now = getTimeStamp()
    local lessTime = self.showFinishTime - now
    if lessTime > 0 then
        self.ui.m_pLabelTTF71:setString(getLang("650192",format_time(lessTime)))
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

function KingdomPortalView:updateRankTimer(dt)
    if not self.showFinishTime or self.showFinishTime <= 0 then
        local now = getTimeStamp()
        if now < self.rankEndAt then
            self.ui.m_rankTimeLabel:setString(getLang("650315",format_time(self.rankEndAt - now)))
        elseif now < self.actEndAt then
            self.ui.m_rankTimeLabel:setString(getLang("650316",format_time(self.actEndAt - now)))
        else
            self.ui.m_rankTimeLabel:setString("")
            if self.rankEntry ~= nil then
                self:getScheduler():unscheduleScriptEntry(self.rankEntry)
                self.rankEntry = nil
            end
        end
    end
end

function KingdomPortalView:refreshView()
    local data = self.ctl:getData(self.actId)
    local heroTbl = data.donateProcessArray
    self:addHeroIcons(heroTbl)
    self:setProgressInfo(data)
    self.showFinishTime, self.rankEndAt, self.actEndAt = self.ctl:getShowFinishTime()
    local now = getTimeStamp()
    if self.showFinishTime > now then --开门中
        self:updateTime()
        if self.entry ~= nil then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end    
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))
    elseif self.showFinishTime == 0 then
        self.ui.m_pLabelTTF71:setString(getLang("650299"))
    elseif 0 < self.showFinishTime and self.showFinishTime < now then --传送门已开启
        self.ui.m_pLabelTTF71:setString(getLang("650298"))
    end

    if not self.showFinishTime or self.showFinishTime <= 0 then
        if self.rankEndAt and self.actEndAt and (now < self.rankEndAt or now < self.actEndAt) then
            self:updateRankTimer()
            if self.rankEntry ~= nil then
                self:getScheduler():unscheduleScriptEntry(self.rankEntry)
                self.rankEntry = nil
            end    
            self.rankEntry = tonumber(self:getScheduler():scheduleScriptFunc(
                function(dt) self:updateRankTimer(dt) end, 
                1, false))
        else
            self.ui.m_rankTimeLabel:setString("")
        end
    else
        self.ui.m_rankTimeLabel:setString("")
        if self.rankEntry ~= nil then
            self:getScheduler():unscheduleScriptEntry(self.rankEntry)
            self.rankEntry = nil
        end    
        self.rankEntry = tonumber(self:getScheduler():scheduleScriptFunc(
            function(dt) self:updateRankTimer(dt) end, 
            1, false))
    end
end

function KingdomPortalView:addHeroIcons(tbl)    
    self.ui.m_heroIconNode:removeAllChildren()
    local xmlInfo = CCCommonUtilsForLua:getGroupByKey("server_process_level")
    local function getXmlInfoById(heroId)
        for k,v in pairs(xmlInfo) do
            if v.hero_id == heroId then
                return v
            end
        end
    end
    for pos_index = 1, #tbl do
        local heroId = tbl[pos_index].processId
        local maxExp = tonumber(tbl[pos_index].maxExp) or 1900
        local curExp = tonumber(tbl[pos_index].kingdomExp) or 0
        local xmlInfo = getXmlInfoById(heroId)
        local pos = ccp(tonumber(xmlInfo.position_x),tonumber(xmlInfo.position_y))
      
        local head_info = {heroId = heroId,maxExp = maxExp, curExp = curExp,title = xmlInfo.hero_dialog}                
        local head = Drequire("game.FestivalActivities.kingdomTrans.KingdomHeroHeadNode"):create(head_info,pos_index)        
        self.ui.m_heroIconNode:addChild(head) 
        head:setPosition(pos)
        head:setScale(0.9)
        local marchLine = CCLineBatchedSprite:call("createForLua", "bthunder128.png", pos, ccp(0,0), 128, 58,true)
        marchLine:setColor(cc.c3b(255,181,255))
        self.ui.m_lineNode:addChild(marchLine)  
    end
end

function KingdomPortalView:addSpine()    
    --spine动画
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "heroActPortalDoor.json"
    local atlas = dpath .. "sk_heroActPortalDoor.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation", true)
            self.ui.m_nodeBg:addChild(animationObj)
         
        end
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particle2 = ParticleController:call("createParticleForLua", plistPath.."dot_blue.plist")
    self.ui.m_liziPar:addChild(particle2)
    self.animationManager:runAnimationsForSequenceNamed("loop")
end

function KingdomPortalView:setProgressInfo(data)
    local curPro = self.ctl:getCurProcess()
    self.ui.m_proLabel:setString(getLang("650188",string.format( "%.2f%%",curPro*100)))
    curPro = math.min(curPro,1)
    curPro = math.max(curPro,0)
    self.ui.m_pProgress_exp:setScale(curPro)
    if self.ctl:checkCanOpenDoor() and self.showFinishTime > getTimeStamp() then
        self.ui.m_openDoorLabel:setVisible(true)
    end
end

--开门
function KingdomPortalView:onClickDoor() 
    if 0 < self.showFinishTime and self.showFinishTime < getTimeStamp() then
        if CCCommonUtilsForLua:isFunOpenByKey("sky_on") and not isCrossServerNow() then -- 开天空之境
            local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
            PopupViewController:addPopupInView(view)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100331"))
        end
        return
    end
    if self.ctl:checkCanOpenDoor() then
        self.ctl:openDoor(self.actId)
        self.ui.m_openDoor:setEnabled(false)
    end
end

return KingdomPortalView