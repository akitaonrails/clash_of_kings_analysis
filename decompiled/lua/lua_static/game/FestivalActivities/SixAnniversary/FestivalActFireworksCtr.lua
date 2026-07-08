----------------
--烟花活动控制类
----------------



local FestivalActFireworksCtr = class("FestivalActFireworksCtr")

-------------------------------- cmd end --------------------------------
local   FestivalActFireworksInstance = nil

local FestivalActFireworksInstance = FestivalActFireworksInstance or nil
function FestivalActFireworksCtr.getInstance()
	if FestivalActFireworksInstance == nil then
		FestivalActFireworksInstance = FestivalActFireworksCtr.new()
	end
	return FestivalActFireworksInstance
end

function FestivalActFireworksCtr:ctor()
     self.itemNum = 0
     self.actId = "57551"
     local para8 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para8") 
     self.constFireTime = para8 == "" and 5 or tonumber(para8) --播放烟花后这个时间内 可以看见相应点烟花
     self.outCityFirePoints = {}
     --动画数据
      self.fireworkAniData = {}
      local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
      --para3 = "sk_firework.atlas;firework.json;in_city_1,in_city_2;6|sk_firework.atlas;firework.json;out_city_1,out_city_2,out_city_3;9"
      local temp = string.split(para3,"|")
      if next(temp) ~= nil and #temp >0 then
         for i,v in ipairs(temp) do
               self.fireworkAniData[i] = {}
            local temp1 = string.split(v,";")
            if #temp1 > 2 then
                  self.fireworkAniData[i] = {atlas = temp1[1],json = temp1[2],name = string.split(temp1[3],","),times = tonumber(temp1[4] or 1) }
            end
         end
      end
end

function FestivalActFireworksCtr:reqData(activityId)
      utils.requestServer( 'festivalview.data', 
      {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
      
        self:parseData(tbl)
      end )
end

function FestivalActFireworksCtr:parseData(tbl)
	--dump(tbl,"FestivalActFireworksCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	 
  if tbl.itemId then
     self.itemId = tbl.itemId
    
  end 
  if not self.buffers then
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para4")
    --para4 = "101274,101274,dragon_skill_1.png|101274,101274,dragon_skill_1.png|101274,101274,215525_item.png|101274,101274,215525_item.png"

    local bufferStr = string.split(para4,"|")
    self.buffer = {}
    if next(bufferStr) ~= nil then
      for i,v in ipairs(bufferStr) do
         local temp = string.split(v,",")
         if next(temp)~= nil then
            local data = {name = getLang(temp[1]),desc = getLang(temp[2],0,0),descDialog = temp[2],pic = temp[3],index = i,level = 0, endTime = 0}
            table.insert(self.buffer,data)
         end
        
       end
    end
   
  end
     
  if tbl.buffs then
     for i,v in ipairs(tbl.buffs ) do
       local data = self.buffer[tonumber(v.index)]
       if  data then
         
          data.index = v.index
          data.level = tonumber(v.level) 
          data.endTime =  tonumber(v.duration) + getTimeStamp()
          data.desc = getLang(data.descDialog,v.value or 0,v.buffTime or 0 )
        end
     end
  end

  if tbl.rewardId then
     self.rewardId = tbl.rewardId  
  end
  if tbl.time then
     self.freeCdTime = tonumber(tbl.time) + getTimeStamp()
  end
  if tbl.name then
     self.rankFirst = 
     {
       name = tbl.name,
       pic = tbl.pic,
       picver = tonumber(tbl.picver),
       allianceName = tbl.allianceName or ""
     }

  end

  if tbl.count then
     self.itemNum = tonumber(tbl.count)
  end
  if tbl.points then
      local endTime = getTimeStamp() +self.constFireTime
      local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
      local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
      table.insert(tbl.points,tostring(selfIndex))
      self:handleFireworksPoint(tbl.points,endTime)
  end
  ---配置
 

  CCSafeNotificationCenter:postNotification("FestivalActFireworks_refresh")
 
end
function FestivalActFireworksCtr:reqRank(activityId)
      utils.requestServer( 'festivalview.data3', 
            {{"activityId",CCString:create(activityId)},{"page",CCInteger:create(1)}}, nil, function ( tbl )
            
              self:parseRankData(tbl)
        end )
end
function FestivalActFireworksCtr:parseRankData(tbl)
  --dump(tbl,"FestivalActFireworksCtr:parseRankData-----")
  if tbl.selfRank then
      self.selfRank = tonumber(tbl.selfRank)
  end
  if tbl.count then
     self.count = tonumber(tbl.count)
  end
  if tbl.ranks then
    self.rankData = {}
     local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tbl.infoDic.activityId, "para5")
    -- para5 = "list_1.png;list_12.png;list_13.png"
     local temp = string.split(para5,";")
     for i,v in ipairs( tbl.ranks) do
       local data = {}
       data.rank = tonumber(v.rank)
       data.pic = v.pic
       data.picVer = tonumber(v.picver)
       data.name = v.name
       data.allianceName = v.allianceName or ""
       data.count = v.count
       data.itemId =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tbl.infoDic.activityId, "para1")
       data.bg = temp[data.rank] or ""
       data.uid =  v.uid
       table.insert(self.rankData,data)
     end

  end
  
  CCSafeNotificationCenter:postNotification("FestivalActFireworksRank_refresh")
    
end
function FestivalActFireworksCtr:reqFreeReward(activityId)
	    utils.requestServer( 'festivalview.data2', 
            {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
            --dump(tbl,"reqFreeReward-----")
            if tbl.awards then
               createTableFlyReward(tbl.awards)
            end
            self:parseData(tbl)
            CCSafeNotificationCenter:postNotification("FestivalActFireworks_refresh")
        end )
end

--点燃烟花
function FestivalActFireworksCtr:reqFire(activityId,num)
     utils.requestServer( 'festivalview.data1', 
            {{"activityId",CCString:create(activityId)},{"count",CCInteger:create(num)}}, nil, function ( tbl )
           
              if tbl.awards then
                 createTableFlyReward(tbl.awards)
              end
              self:parseData(tbl)
             CCSafeNotificationCenter:postNotification("FestivalActFireworks_refresh")
        end )

	-- local dict = CCDictionary:create()
 --   dict:setObject(CCString:create(tbl.infoDic.activityId), "activityId")
 --   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end
---城内外放烟花
function FestivalActFireworksCtr:fireInCity()
  -- body
  local sceneId = SceneController:call("getCurrentSceneId")
  if sceneId ~= SCENE_ID_MAIN then return end
      if not self.fireworkAniData then return end
      local aniData = self.fireworkAniData[1]
      
      local winSize = cc.Director:getInstance():getIFWinSize()
      local pos = {cc.p(winSize.width/2,winSize.height/2),cc.p(winSize.width/2-160,winSize.height/2 +250),cc.p(winSize.width/2+250,winSize.height/2 +160)}
     
      for i=1,aniData.times do
         local animation = self:createAnimation(aniData.atlas,aniData.json,"")
         
         if animation then
            
             local scene  = CCDirector:sharedDirector():getRunningScene()
             scene:addChild(animation)
           
             local posIndex = (i - 1)%3 + 1
             animation:setPosition(pos[posIndex])
             local delay = cc.DelayTime:create(1*(i-1))
            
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
--城外 每个点 放烟花
function FestivalActFireworksCtr:fireOutCityPoint( point )
  -- body
  point = tostring(point)
  if not self.outCityFirePoints[point] then
     return
  end
  local endTime = self.outCityFirePoints[point]
  if  getTimeStamp() >= endTime then
      self.outCityFirePoints[point] = nil
      return 
  end

  local cityInfo = WorldController:call("getCityInfoByIndex", tonumber(point))
 
  if   not cityInfo then
       return
  end
  if not self.fireworkAniData then return end
  local aniData = self.fireworkAniData[2]
  if not aniData then return end

  local tilePt = WorldController:call('getPointByIndex', tonumber(point))
  local viewPt = WorldController:call('getViewPointByTilePoint', tilePt)
 
  local random = math.random(1,#aniData.name)
  local aniName = aniData.name[random]
     
   local animation = self:createAnimation(aniData.atlas,aniData.json,aniName)
   local times = 1
   if animation then
      local world = WorldMapView:call("instance")
      if not world then return end
      local cityNode = world:call("getAreaAniNode")
      if not cityNode then return end
      self.outCityFirePoints[point] = nil
      cityNode:addChild(animation)
      animation:setPosition(cc.p(viewPt.x,viewPt.y + 200))
      animation:setAnimation(0, aniName, false)
      local function animationCallBack( event )
          if  animation then
           if times < aniData.times then
              animation:setAnimation(0, aniName, false)
              times = times + 1
           else
             animation:removeFromParent()
           end
         end      
      end 
       animation:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
    end

   
end

function FestivalActFireworksCtr:handleFireworksPoint(tbl,endTime)
     if not tbl or next(tbl) == nil then return end
     for i,v in ipairs(tbl) do
         self.outCityFirePoints[v] = endTime
      end

    PopupViewController:call("forceClearAll", true)
    local sceneId =  SceneController:call("getCurrentSceneId")
    if sceneId == SCENE_ID_WORLD then
          for k,v in pairs( self.outCityFirePoints) do
             self:fireOutCityPoint(k)
         end
    elseif sceneId == SCENE_ID_MAIN then
        self:fireInCity()
    end
     
     
end

function FestivalActFireworksCtr:pushFireworksPoint(tbl)
      --dump(tbl,"pushFireworksPoint-------")
      local endTime = tonumber(tbl.time)+self.constFireTime
      self:handleFireworksPoint(tbl.points,endTime)
end


function FestivalActFireworksCtr:createAnimation( fileName,josnName,aniName )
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

function FestivalActFireworksCtr:getRedDotNum( actId )
	-- body
   
	return 0
end




return FestivalActFireworksCtr