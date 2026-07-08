--漫游东大路 控制类
local EastRoadCtl = class("EastRoadCtl")
local _EastRoadInstance = nil

function EastRoadCtl.getInstance()
    if not _EastRoadInstance then
        _EastRoadInstance = EastRoadCtl.new()
    end

    return _EastRoadInstance
end

function EastRoadCtl:ctor()
   self.actId = "57622"
   self.fireworkAniData = {}
   local para6 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "par6")
   if para6 == "" then
      para6 = "sk_firework.atlas;firework.json;in_city_1,in_city_2;12"
   end
   local temp = string.split(para6,";")
   self.fireworkAniData = {atlas = temp[1],json = temp[2] ,name = string.split(temp[3],","),times = tonumber(temp[4] or 1) }
end
--主界面信息
function EastRoadCtl:reqData(successCallBack)
    utils.requestServer( 'travelEast.getMainView', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               if successCallBack then
                  successCallBack()
               end
            end ,nil)

end
function EastRoadCtl:parseData(tbl)
   -- dump(tbl,"EastRoadCtl:parseData------",10)
    --状态,1-捐献，2-启航
    if tbl.state then
        self.state = tonumber(tbl.state) 
    end
    --捐献开始时间
    if tbl.donateStart then
        self.donateStart = tonumber(tbl.donateStart) /1000
    end
    --捐献结束时间
    if tbl.donateEnd then
        self.donateEnd = tonumber(tbl.donateEnd) /1000
    end
    --今日积分
    if tbl.todayScore then
        self.todayScore = tonumber(tbl.todayScore) 
    end
    --宝箱信息
    if tbl.box_information then
        self.scoreData = {}
        for i,v in ipairs(tbl.box_information) do
            local reward = {}
            reward.id = v.target_id
            reward.reward = v.reward_id
            reward.index = i
            reward.target = tonumber(v.target_score)
            reward.gained = v.has_got == "1"--0-未达到条件，不能领取，1-已领取，2-达到条件，可以领取
            
            table.insert(self.scoreData,reward)
        end
        table.sort( self.scoreData,function ( a,b )
                return a.index < b.index
             end)
    end
	
    CCSafeNotificationCenter:postNotification("EastRoad_refresh")
end
--捐献界面
function EastRoadCtl:reqDonateInfo(successCallBack)
    utils.requestServer( 'travelEast.getDonateView', 
            {}, nil, function ( tbl )
                self.donateItems = {}
                for i,v in ipairs(tbl.itemArray) do
                    local item = {itemId = v.itemId,num = tonumber(v.perNum),score = tonumber(v.score)}
                    table.insert( self.donateItems,item)
                end
                --加一条特殊通用道具捐献
                if tbl.types then
                    table.insert( self.donateItems,{itemId = 0,name = "52045284",desc = "52045285"})
                end
                if tbl.score then
                    self.commonDonateScore = tonumber(tbl.score)
                end
               
                CCSafeNotificationCenter:postNotification("EastRoad_refresh")
                if successCallBack then
                   successCallBack()
                end
            end ,nil)
end
--捐献
function EastRoadCtl:reqDonate(itemId,itemNum,successCallBack)
    utils.requestServer( 'travelEast.donate', 
            {{"itemId",CCString:create(itemId)},{"itemNum",CCInteger:create(itemNum)}}, nil, function ( tbl )
                if tbl.score then
                   self.todayScore = tonumber(tbl.score)
                end
               
                --提示捐献成功
                LuaController:flyHint("", "", getLang("164116")) 
                --更新道具数量
                local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
                if info then
                    local num = math.max(info:call("getCNT") - itemNum,0)
                    info:call("setCNT",num)
                end
                CCSafeNotificationCenter:postNotification("EastRoad_refresh")
                if successCallBack then
                   successCallBack()
                end
            end ,nil)
end

--领奖
function EastRoadCtl:reqReward(targetId,index,successCallBack)
    utils.requestServer( 'travelEast.gainScoreReward', 
            {{"targetId",CCString:create(targetId)}}, nil, function ( tbl )
                if not table.isNilOrEmpty(tbl.reward) then
                    createTableFlyReward(tbl.reward)
                end
                if self.scoreData[index] then
                   self.scoreData[index].gained = true
                end
                CCSafeNotificationCenter:postNotification("EastRoad_refresh")
                if successCallBack then
                   successCallBack()
                end
               
             end ,nil)
end

function EastRoadCtl:isOpen( ... )
    if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("travel_east") == false then return end
    CCLoadSprite:call("loadDynamicResourceByName", "EastRoad_face")
    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
           return true
        end
    end
    return false
end
function EastRoadCtl:playFireWork()
     
     if  self.state == 2 then
        local localStr = table.concat({"isPlayEastRoadFirework",PlayerInfoController:getUid()})
        local ispop = cc.UserDefault:getInstance():getBoolForKey(localStr , false)
        if not ispop then
            self:fireInCity()
            cc.UserDefault:getInstance():setBoolForKey(localStr , true)
        end
     end
end
function EastRoadCtl:fireInCity()
    -- body
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_MAIN then return end
        if not self.fireworkAniData then return end
        local aniData = self.fireworkAniData
        
        local winSize = cc.Director:getInstance():getIFWinSize()
        local pos = {cc.p(winSize.width/2,winSize.height/2),cc.p(winSize.width/2-160,winSize.height/2 +250),cc.p(winSize.width/2+250,winSize.height/2 +160)}
        local delayTime = 0
        for i=1,aniData.times do
          
           local animation = self:createAnimation(aniData.atlas,aniData.json,"")
           animation:setScale(1.5)
           if animation then
              
               local scene  = CCDirector:sharedDirector():getRunningScene()
               scene:addChild(animation)
             
               local posIndex = (i - 1)%3 + 1
               animation:setPosition(pos[posIndex])
               
               local waitTime = posIndex == 3 and 0.5 or 0 
               local delay = cc.DelayTime:create(delayTime)
               delayTime =  delayTime + 0.5 + waitTime
               animation:runAction(cc.Sequence:create(delay, cc.CallFunc:create(function ( ... )
                 -- body
                    local aniIndex = (i - 1)%(#aniData.name)  + 1
                    animation:setAnimation(0, aniData.name[aniIndex], false)
                    
                    local function animationCallBack( event )
                   
                        animation:removeFromParent()
                     
                    end 
                     animation:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
  
               end)))
           end
        end
      
  end

function EastRoadCtl:createAnimation( fileName,josnName,aniName )
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
  
    local json = rootPath .. josnName
    local atlas = rootPath .. fileName
  
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
       local animationObj = IFSkeletonAnimation:call("create", json, atlas)
     
      if animationObj then          
       
        return animationObj
      end
    end
  
    return nil
  end

function EastRoadCtl:showPopView()
    local view = Drequire("game.EastRoad.EastRoadMainView"):create()
    PopupViewController:addPopupInView(view)
end
function EastRoadCtl:purge()
    _EastRoadInstance = nil
end

function EastRoadCtl:getIconConfig()
    return {iconName = "game.EastRoad.NightEastRoadIcon", iconType = 11, scene = 'night', activityId = self.actId}
end
function EastRoadCtl:tryCreateIcon()
    if self:isOpen() then
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
    end
end

return EastRoadCtl
