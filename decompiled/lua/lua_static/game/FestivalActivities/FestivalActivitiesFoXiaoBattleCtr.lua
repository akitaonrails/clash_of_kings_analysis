---拂晓作战 控制类
local FestivalActivitiesFoXiaoBattleCtr = class("FestivalActivitiesFoXiaoBattleCtr")


-------------------------------- cmd begin --------------------------------
--分享
local FestivalActivitiesFoXiaoBattleShareCmd = class("FestivalActivitiesFoXiaoBattleShareCmd",LuaCommandBase)
function FestivalActivitiesFoXiaoBattleShareCmd.create(actID)	
	local ret = FestivalActivitiesFoXiaoBattleShareCmd.new()
	ret:initWithName("festivalview.share")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActivitiesFoXiaoBattleShareCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    tbl.isNotPlayAnimation = true
    FestivalActivitiesFoXiaoBattleCtr.getInstance():parseShareData(tbl)
    return true
end

---搜索
local FestivalActivitiesFoXiaoBattleExploreCmd = class("FestivalActivitiesFoXiaoBattleExploreCmd",LuaCommandBase)
function FestivalActivitiesFoXiaoBattleExploreCmd.create(actID)	
	local ret = FestivalActivitiesFoXiaoBattleExploreCmd.new()
	ret:initWithName("festivalview.unlockReward")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActivitiesFoXiaoBattleExploreCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActivitiesFoXiaoBattleCtr.getInstance():parseExploreData(tbl)
    return true
end


---攻击
local FestivalActivitiesFoXiaoBattleAttackCmd = class("FestivalActivitiesFoXiaoBattleAttackCmd",LuaCommandBase)
function FestivalActivitiesFoXiaoBattleAttackCmd.create(actID)	
	local ret = FestivalActivitiesFoXiaoBattleAttackCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActivitiesFoXiaoBattleAttackCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
   FestivalActivitiesFoXiaoBattleCtr.getInstance():parseAttackData(tbl)
    return true
end
---点击分享
local FestivalActivitiesFoXiaoBattleHitShareCmd = class("FestivalActivitiesFoXiaoBattleHitShareCmd",LuaCommandBase)
function FestivalActivitiesFoXiaoBattleHitShareCmd.create(actID,uid)	
	local ret = FestivalActivitiesFoXiaoBattleHitShareCmd.new()
	ret:initWithName("festivalview.reward1")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("uid", CCString:create(uid))
	ret:send() 
end
function FestivalActivitiesFoXiaoBattleHitShareCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
   -- dump(tbl,"FestivalActivitiesFoXiaoBattleHitShareCmd-----")
    if type(tbl) == "boolean" then 
      
        return tbl
    end

    FestivalActivitiesFoXiaoBattleCtr.getInstance():shareToChat("FoXiaoBattle_getShare")
   
    return true
end




-------------------------------- cmd end --------------------------------

local  FestivalActivitiesFoXiaoBattleInstance =  FestivalActivitiesFoXiaoBattleInstance or nil
function FestivalActivitiesFoXiaoBattleCtr.getInstance()
	if  FestivalActivitiesFoXiaoBattleInstance == nil then
		 FestivalActivitiesFoXiaoBattleInstance = FestivalActivitiesFoXiaoBattleCtr.new()
	end
	return  FestivalActivitiesFoXiaoBattleInstance
end

function FestivalActivitiesFoXiaoBattleCtr:ctor()
    self.LINE_NUM = 4
    self.rewardIdsList={} ----展示的处理好的 标题 和 rewarid
    self.rewards = {} ---全部的奖励数据

    ---处理数据使用
    self.titleData = {} -- 标题数据
    self.sortRewardIds = {} --- 排好序的 rewardId
    self.sortColor = {}---排好序的color
    self.state = 1 --1 ：初始状态   2：点击搜索   3 搜索成功，攻击状态    4 点击攻击     5 攻击成功
  
end

function FestivalActivitiesFoXiaoBattleCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
	-- local cmd = FestivalActivitiesData.create(tostring(activityId))
	-- cmd:send()
end

function FestivalActivitiesFoXiaoBattleCtr:reqShare(activityId)
	FestivalActivitiesFoXiaoBattleShareCmd.create(activityId)
end

function FestivalActivitiesFoXiaoBattleCtr:reqExplore(activityId)
	FestivalActivitiesFoXiaoBattleExploreCmd.create(activityId)
end

function FestivalActivitiesFoXiaoBattleCtr:reqAttack(activityId)
	FestivalActivitiesFoXiaoBattleAttackCmd.create(activityId)
end
function  FestivalActivitiesFoXiaoBattleCtr:reqHitShare(activityId,uid)
	FestivalActivitiesFoXiaoBattleHitShareCmd.create(activityId,uid)
end
function FestivalActivitiesFoXiaoBattleCtr:parseData(tbl, params)
	--dump(tbl,"FestivalActivitiesFoXiaoBattleCtr---parseData-",10)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

    if tbl.shared_num then
    	self.sharedNum = tonumber( tbl.shared_num )
    end
    if tbl.shared_limit then
    	self.sharedLimit = tonumber( tbl.shared_limit )
    end
    if tbl.itemId then
    	self.itemId = tbl.itemId
    end
    if tbl.is_searched then
        self.state = tbl.is_searched == "1" and 3 or 1
    end
    
	if tbl.reward then
		self.rewards = {}
		self.sortRewardIds = {}
		self.titleData = {}
      self.sortColor = {}       
        local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para2")
		   --local para2 = "putong.png,670828;xiyou.png,670829;gaoji.png,670830"
        local titleStr =  string.split(para2,";")
      
        if next(tbl.reward) ~= nil and #tbl.reward >0 then

        	for i,v in ipairs(tbl.reward) do
        	    if  not self.sortRewardIds[v.color] then
        	    	 local oneTitle = string.split(titleStr[tonumber(v.color)],",")
        	    	  self.sortRewardIds[v.color] = {}
                    ---标题数据

        	    	  local titleData = {}
        	    	   titleData.color = v.color
				           titleData.title = oneTitle[2]
				           titleData.openFlag = 1
                   titleData.bgPic = oneTitle[1]
				           self.titleData[v.color] = titleData
                   table.insert(self.sortColor,v.color)
				       end
        	    --存上全部数据
        	    local data = {}
        	    data.color = v.color
        	    data.status = tonumber( v.status)
        	    data.rewardId = v.rewardId
        	    if next(v.rewards) ~= nil then
        	    	data.item ={itemId = v.rewards[1].value.id,num = v.rewards[1].value.num,type = 0 }
        	    end

        	   
        	    self.rewards[v.rewardId] =  data
        	    table.insert(self.sortRewardIds[v.color],v.rewardId)
            end
        end

        ---分类排序

        ---展示按照颜色从高到低排序
        table.sort( self.sortColor, function ( a,b )
          -- body
            return tonumber(a) > tonumber(b)
        end )

       for k,v in pairs(self.sortRewardIds) do
           self:rewardSort(v)
       end
       self:refreshRewardData()
        self.isNotPlayAnimation = false
        CCSafeNotificationCenter:postNotification("FestivalActivitiesFoXiaoBattleNode_refreshui")
       
        -- dump( self.rewards,"self.rewards----")
        --dump(self.sortRewardIds,"self.sortRewardIds----")
         -- dump(self.titleData,"self.titleData----")
        -- dump(self.sortColor,"self.sortColor----")
    end

end
function FestivalActivitiesFoXiaoBattleCtr:parseExploreData(tbl)
	--dump(tbl,"parseExploreData----------",10)
	 local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
    
    self.state = 3
     self.isNotPlayAnimation = false
   CCSafeNotificationCenter:postNotification("FestivalActivitiesFoXiaoBattleNode_refreshui")

end

function FestivalActivitiesFoXiaoBattleCtr:parseAttackData(tbl)
	--dump(tbl,"parseAttackData--------",10)
	 local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
    self.state = 1

    if tbl.reward then
        local allRewards = {}
        for k, v in pairs(tbl.reward) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end

   if tbl.rewardId then
       local rewardId = tbl.rewardId

       if self.rewards[rewardId] then
           self.rewards[rewardId].status = 1

           self:rewardSort(self.sortRewardIds[ self.rewards[rewardId].color])
          
           self:refreshRewardData()

        end
  end
  self.isNotPlayAnimation = false
  
  CCSafeNotificationCenter:postNotification("FestivalActivitiesFoXiaoBattleNode_refreshui")
  
end
function FestivalActivitiesFoXiaoBattleCtr:parseShareData(tbl)
     local activityId = tbl.infoDic.activityId
    if not activityId or activityId == "" then
        return
    end
     --dump(tbl,"parseShareData------")
     self:shareToChat("FoXiaoBattle_share",activityId)
    self.sharedNum = math.max(0, self.sharedNum + 1)
    self.isNotPlayAnimation = true
    CCSafeNotificationCenter:postNotification("FestivalActivitiesFoXiaoBattleNode_refreshui")

end
 function FestivalActivitiesFoXiaoBattleCtr:rewardSort( tbl)
			-- body
    if not tbl then return end

	table.sort( tbl, function ( rewarid1,rewarid2 )
		-- body
		local a = self.rewards[rewarid1]
		local b = self.rewards[rewarid2]
		if not a or not b then
			return false
		end

		if a.status == b.status then
			return tonumber(a.rewardId) < tonumber(b.rewardId)
		else
			return tonumber(a.status) < tonumber(b.status)
		end
	end )
end
function FestivalActivitiesFoXiaoBattleCtr:refreshRewardData( ... )
	-- body

   self.rewardIdsList = {}
 
    for i,v in ipairs( self.sortColor) do
       local titleData = self.titleData[v]
       if titleData then
          table.insert(self.rewardIdsList,titleData)
          local firsrIndex = #self.rewardIdsList
          if titleData.openFlag == 1 then
            local index = 1
            for j,rewardId in ipairs(self.sortRewardIds[titleData.color]) do
                   local index = math.floor((j-1)/4) +1 + firsrIndex
                 
                   if not self.rewardIdsList[index] then
                       self.rewardIdsList[index] = {}
                    
                   end

               table.insert(self.rewardIdsList[index],rewardId)
            end
          end

       end
    
    end
  
    
	CCSafeNotificationCenter:postNotification("FestivalActivitiesFoXiaoBattleNode_refreshTbl")
end

function FestivalActivitiesFoXiaoBattleCtr:shareToChat(key,actId)
	  local playerInfo = GlobalData:call("getPlayerInfo")
     if type == 1 then
     	
	    if playerInfo:call("isInAlliance") == false then
	        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
	        return
	    end
     end
	local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    local actid = actId or ""
    local dialog =  key == "FoXiaoBattle_share" and "670824" or "670825"
    local param = 
    {
        key = key,
        uid = mineUid,
        actId = actid,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = dialog,
        post = 39,
        extra = 
        {     
        	sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 0,
            recordClickStatu = 0,
        	contentInfo = 
            {
              contentType = 2,
              clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
             }
        }
    }
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    if key == "FoXiaoBattle_share" then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("4100027"))
    end
    
end
function FestivalActivitiesFoXiaoBattleCtr:handleClickMessage( pData)
    -- body
   -- dump(pData,"handleClickMessage----")
     FestivalActivitiesFoXiaoBattleHitShareCmd.create(pData.actId,pData.uid)
     
end
--奖池是否为空
function FestivalActivitiesFoXiaoBattleCtr:getIsRewardPoolEmpty()
  for k,v in pairs(self.rewards) do
      if v.status ~= 1 then
         return  false
      end
  end
  return true
end

function FestivalActivitiesFoXiaoBattleCtr:getRedDotNum(activityId)
	local redDotNum = 0	
	return redDotNum
end

return FestivalActivitiesFoXiaoBattleCtr
