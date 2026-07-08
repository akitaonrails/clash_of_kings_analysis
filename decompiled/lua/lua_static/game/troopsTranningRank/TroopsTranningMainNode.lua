--厉兵秣马 传奇领主界面
local TroopsTranningMainNode = class("TroopsTranningMainNode", cc.Layer)

function TroopsTranningMainNode:ctor(size)
    self.size = size
   
    self.ctrl = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
   
end
function  TroopsTranningMainNode:create(size)
    local view = TroopsTranningMainNode.new(size)
    Drequire("game.troopsTranningRank.TroopsTranningMainNode_ui"):create(view, 0, size)
    if view:initNode() then return view end
end
function TroopsTranningMainNode:initNode()
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    -- 适配
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
  
    self:initParticle()
  
  
    return true
end

function TroopsTranningMainNode:initParticle()
    local tblParticle = 
    {
		"dot_blue",
		"dot_yellow",
    }
    
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    for _, v in ipairs(tblParticle) do
        local plistPath = string.join("", rootPath, "skinparticle/", v, ".plist")
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setPosition(self.size.width / 2, self.size.height / 2)
            self:addChild(particle)
        end
    end
end

function TroopsTranningMainNode:refreshNode()
    for index = 1, 3 do
        self.ui["m_lbScore"..index]:setString(getLang("42600042"))
    end
  
    if self.ctrl.top3Arr then
        local count = #self.ctrl.top3Arr
        for index = 1, count do
            local info = self.ctrl.top3Arr[index]
            local score = atoi(info.score)
            self.ui["m_lbCountry"..index]:setString(getLang("110023", info.sid))
            local kingName =  info.kingName ~= "" and  info.kingName or getLang("682328")
            self.ui["m_lbName"..index]:setString(getLang("110025",kingName))
            self.ui["m_lbScore"..index]:setString(getLang("138008",CC_CMDITOA(score)))
            local pic  =  info.pic and info.pic ~= "" and info.pic or "g044.png"
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, pic, info.picfraId, atoi(info.picVer), 58)
            self.ui["m_nodeHead"..index]:removeAllChildren()
            self.ui["m_nodeHead"..index]:addChild(headIcon)

            -- local body = info.pic .. "_middle.png"
            local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", info.pic)
            local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 218, true)
            self.ui["m_nodeBody"..index]:removeAllChildren()
            self.ui["m_nodeBody"..index]:addChild(icon)
        end
    end 

    self.ui.m_text1:setString(getLang("138008",CC_CMDITOA(self.ctrl.kingdomSelfScore)) )
    self.ui.m_text3:setString(getLang("138012",CC_CMDITOA(self.ctrl.totalScore)))
  

    if tonumber(self.ctrl.kingdomSelfRank) <= 0 then
        self.ui.m_text2:setString(getLang("138009",getLang("42600011")))
    else
        self.ui.m_text2:setString(getLang("138009", CC_CMDITOA(self.ctrl.kingdomSelfRank)))
    end

    if self.ctrl.selfRank <= 0 then
        self.ui.m_text4:setString(getLang("138013", getLang("42600011")))
    else
        self.ui.m_text4:setString(getLang("138013", CC_CMDITOA(self.ctrl.selfRank)))
    end

    self.ui.m_text5:setString(getLang("138034",CC_CMDITOA(self.ctrl.totalScore)))
    self.ui.m_text6:setString(getLang("138008",CC_CMDITOA(self.ctrl.kingdomSelfScore)))

    ---积分进度进度两个
    for i = 1, 2 do
        local scoreData = self.ctrl.scoreData[i]
        if scoreData then
            local parent = self.ui["m_nodePro"..i]
             local progressBarSize = parent:getContentSize()
             local viewWidth = progressBarSize.width
            
              local progressView =
                 createACommonProgressView(
                 scoreData.award,
                 scoreData.pro,
                 function(one)
                    self.ctrl:reqBoxReward( scoreData.type,one.index)
                 end,
                 viewWidth
             )
             if  progressView then
                 parent:removeAllChildren()
                 progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
                 parent:addChild(progressView)
             end
         end
        
    end
end

function TroopsTranningMainNode:initSpine()
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    
    local skin_file = rootPath .. "sk_jiaren.atlas" 
    local skin_json = rootPath .. "sk_jiaren.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local spineObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if spineObj then
            spineObj:setAnimation(0, "all", true)
            self.ui.m_spineNode:addChild(spineObj)
        end
    end
end

function TroopsTranningMainNode:onEnterFrame()
    if not self.ctrl.addScoreEndTime then return end
   if self.ctrl.addScoreEndTime >  getTimeStamp() then
        --150284=距离活动结束时间：{0}
       self.ui.m_timeText:setString(getLang("150284",format_time(self.ctrl.addScoreEndTime - getTimeStamp())))
    else
       --显示 52145731=活动已结束，距离发奖时间：{0}
       if self.ctrl.endTime > getWorldTime() then
          self.ui.m_timeText:setString(getLang("52145731",format_time(self.ctrl.endTime -  getWorldTime())))
       else
          self:getScheduler():unscheduleScriptEntry(self.entry)
       end
    end
end



function TroopsTranningMainNode:onEnter()
    self:onEnterFrame()
    self.ctrl:reqData()

    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.refreshNode, "TroopsTranning_refresh")
end

function TroopsTranningMainNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "TroopsTranning_refresh")
end

function TroopsTranningMainNode:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52145710"))
    PopupViewController:addPopupView(view)
end

function TroopsTranningMainNode:onClickDonate()
    local view = Drequire("game.troopsTranningRank.TroopsTranningScore"):create()
    PopupViewController:addPopupView(view)
   
end

-- function TroopsTranningMainNode:onClickNo(pSender, event)
--     local tag = pSender:getTag()
--     if tag < 1 or tag > 3 then return end
--     if self.ctrl.top3Arr[tag] then
--         local btn = self.ui["m_btnTOP"..tag]
--         btn:setEnabled(false)
--         self.ctrl:openSendView(self.ctrl.top3Arr[tag].sid,function (tbl)
--             btn:setEnabled(true)
--         end)
--     end
-- end





return TroopsTranningMainNode
