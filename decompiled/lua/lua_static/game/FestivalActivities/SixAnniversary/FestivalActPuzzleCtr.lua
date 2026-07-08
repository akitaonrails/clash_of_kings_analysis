----------------
--拼图控制类
----------------



local FestivalActPuzzleCtr = class("FestivalActPuzzleCtr")


-------------------------------- cmd end --------------------------------
local   FestivalActPuzzleInstance = nil

local FestivalActPuzzleInstance = FestivalActPuzzleInstance or nil
function FestivalActPuzzleCtr.getInstance()
	if FestivalActPuzzleInstance == nil then
		FestivalActPuzzleInstance = FestivalActPuzzleCtr.new()
	end
	return FestivalActPuzzleInstance
end

function FestivalActPuzzleCtr:ctor()
  
end

function FestivalActPuzzleCtr:reqData(activityId)
		local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActPuzzleCtr:parseData(tbl)
	--dump(tbl,"FestivalActPuzzleCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	  
    if tbl.ItemArray then
      self.items = {}
      self.itemIds = {}
       for i,v in ipairs(tbl.ItemArray) do
            local item = {itemId = v.itemId,num = tonumber(v.count ),index = i,pic = "pintu_"..i..".png"}
            self.items[item.itemId] = item
             table.insert(self.itemIds,item.itemId)
       end
      
	end
	--积分进度
	self.scoreData = {}
	local function createScoreData(pro,awars,type)
		local data = {}
		data.pro = tonumber(pro)
		data.type = type
		data.award = {}
        for i,v in ipairs(awars) do
            local reward = {}
            reward.reward = v.reward
            reward.index = i
            reward.target = tonumber(v.day)
            reward.gained = v.isOpen == "1"
            
            table.insert(data.award,reward)
        end
        table.sort( data.award,function ( a,b )
            return a.index < b.index
         end)

        return data
	end
	if tbl.loginReward and tbl.loginDay then
	       self.scoreData[2] = createScoreData(tbl.loginDay,tbl.loginReward,0)
	end
  if tbl.jigsawNum and tbl.jigsawReward then
         self.scoreData[1] = createScoreData(tbl.jigsawNum,tbl.jigsawReward,1)
  end

  --是否已领独立奖励
  
     self.isFinishReward = tbl.finish == nil
     self.finishRewardId = tbl.finishReward

  
   ---分享领奖
  
    if tbl.shareReward  then
       self.shareReward = tbl.shareReward
        
    end
   CCSafeNotificationCenter:postNotification("FestivalActPuzzle_refresh")
  
end

---领奖 0 登陆领奖 1 拼图累计领奖  2 拼图完成领奖
function FestivalActPuzzleCtr:reqReward(activityId,type,target,index)

    utils.requestServer( 'festivalview.reward', 
            {{"activityId",CCString:create(activityId)},{"type",CCInteger:create(type)},{"num",CCInteger:create(target)}}, nil, function ( tbl )
           
            self:parseRewardData(tbl,index)
            CCSafeNotificationCenter:postNotification("FestivalActPuzzle_refresh")
        end )

end

function FestivalActPuzzleCtr:parseRewardData(tbl,index)
    --dump(tbl,"parseRewardData------",10)
     local awards = tbl.rewards
     local awardsTbl = {}
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	
   		for i,v in ipairs(awards) do
   			if self.items[v.value.itemId] then
   				self.items[v.value.itemId].num =  tonumber(v.value.count)
   				awardsTbl[v.value.itemId] =  v.value.rewardAdd
   			end
   		end
   	end  

   	if next(awardsTbl) ~= nil then
      self:popGetItemView(awardsTbl)
       end
      
    if index then
      --  --更新宝箱进度状态
        local tag = tbl.infoDic.type == 0 and 2 or 1
        if self.scoreData[tag] and self.scoreData[tag].award[index] then
            self.scoreData[tag].award[index].gained = true
        end
       
    end

    if  tbl.infoDic.type == 2 then
       --拼图完成奖励
       self.isFinishReward = true
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("670948"))

    end
     self.scoreData[1].pro = self:getDifferentPieceNum()
    CCSafeNotificationCenter:postNotification("FestivalActPuzzle_refresh")
end

---分享
function FestivalActPuzzleCtr:reqShare( actId ,itemId)
	-- body

    utils.requestServer( 'festivalview.share', 
            {{"activityId",CCString:create(actId)},{"itemId",CCString:create(itemId)}}, nil, function ( tbl )
            
            self:parseShareData(tbl)
            CCSafeNotificationCenter:postNotification("FestivalActPuzzle_refresh")
        end )
end
function FestivalActPuzzleCtr:parseShareData(tbl)
	 local activityId = tbl.infoDic.activityId
    if not activityId or activityId == "" then
        return
    end
      if self.items[tbl.infoDic.itemId] then
          self.items[tbl.infoDic.itemId].num =   self.items[tbl.infoDic.itemId].num - 1
      end
   
    self:shareToChat("FestivalActPuzzle_share",activityId,tbl.infoDic.itemId)
end

function FestivalActPuzzleCtr:handleClickMessage( pData)
    -- body
 
   utils.requestServer( 'festivalview.reward1', 
            {{"activityId",CCString:create(pData.actId)},{"itemId",CCString:create(pData.itemId)},{"uid",CCString:create(pData.uid)}}, nil, function ( tbl )
            FestivalActPuzzleCtr.getInstance():shareToChat("FestivalActPuzzle_getShare",pData.actId,pData.itemId)
        end )
     
end


function FestivalActPuzzleCtr:shareToChat(key,actId,itemId)
	  local playerInfo = GlobalData:call("getPlayerInfo")
     if key == "FestivalActPuzzle_share" then
     	
	     if playerInfo:call("isInAlliance") == false then
	        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
	        return
	     end
     end
	local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    local actid = actId or ""
    local dialog =  key == "FestivalActPuzzle_getShare" and "670941" or "670940"
   
    local param = 
    {
        key = key,
        uid = mineUid,
        actId = actid,
        itemId = itemId,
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
                replaceWords =
                {
                    {
                      content = CCCommonUtilsForLua:call("getPropById", itemId or "", "name"),
                      contentType = 2,
                      color =  "#0000ff"
                    },
                }
             }
        }
    }
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    if key == "FestivalActPuzzle_share" then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("4100027"))
    end
    
end
---展示 获得的碎片 界面
--itemData = {"36005118" = "num","itemid" = "num"}
function FestivalActPuzzleCtr:popGetItemView( itemData )
	-- body
	for k,v in pairs(itemData) do
	   local pic = self.items[k].pic
  	   local desc =  CCCommonUtilsForLua:call("getPropById", k, "description")
       local name =  CCCommonUtilsForLua:call("getPropById", k, "name")
  	   local data = {num = v,numBg = "title_bg.png",pic = pic ,desc = desc,title = name,btnName = "101313",btnCallBack = function ( ... )
   	    -- body
   	    --播放动画
			        local dict = CCDictionary:create()
               dict:setObject(CCString:create(k), "itemId")
               dict:setObject(CCInteger:create(v), "num")
			        CCSafeNotificationCenter:postNotification("FestivalActPuzzle_palyAni",dict)
	     
        end}
        local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActPuzzleTip")
        PopupViewController:call("addPopupView", view)
		
	end
end

function FestivalActPuzzleCtr:isPuzzleFinished( ... )
	-- body
    local isFinished = true
	for k,v in pairs(self.items) do
		if v.num < 1 then
			isFinished = false
		end
	end
	return isFinished
end
--获得不同碎片的数量 
function FestivalActPuzzleCtr:getDifferentPieceNum( )
  -- body
  local num = 0
   for k,v in pairs(self.items) do
       if v.num > 0 then
          num = num + 1
       end
   end
   return num
end

function FestivalActPuzzleCtr:getRedDotNum( actId )
	-- body
   
	return 0
end




return FestivalActPuzzleCtr