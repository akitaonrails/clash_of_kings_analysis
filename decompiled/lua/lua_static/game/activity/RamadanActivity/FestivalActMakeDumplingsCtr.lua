-------------------------------
---制作饺子控制类
-----------------------------
local FestivalActMakeDumplingsCtr = class("FestivalActMakeDumplingsCtr")



---------领宝箱奖励---

local FestivalActMakeDumplingRewardCmd = class("FestivalActMakeDumplingRewardCmd",LuaCommandBase)
function FestivalActMakeDumplingRewardCmd.create(actID,index)
	local ret = FestivalActMakeDumplingRewardCmd.new()
	ret:initWithName("festivalview.reward1")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end

function FestivalActMakeDumplingRewardCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActMakeDumplingsCtr.getInstance():parseRewardData(tbl)   
    return true
end


-------------------------------- cmd end --------------------------------
local   FestivalActMakeDumplingsInstance = nil

local FestivalActMakeDumplingsInstance = FestivalActMakeDumplingsInstance or nil
function FestivalActMakeDumplingsCtr.getInstance() 
	if FestivalActMakeDumplingsInstance == nil then
		FestivalActMakeDumplingsInstance = FestivalActMakeDumplingsCtr.new()
	end
	return FestivalActMakeDumplingsInstance
end

function FestivalActMakeDumplingsCtr:ctor()
	
	self.activityId = "57512"
	self.localRecipeStr = "makeDumplings_recipe"
    self.itemRecipeData = {}
	self.makeCtr = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
	local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
	 self.items = string.split(tools, ";")
   
	---从本地获得配方
	local localStr = cc.UserDefault:getInstance():getStringForKey(self.localRecipeStr, "")
	if localStr ~= "" then
		local data = string.split(localStr,"|")
		for i=1,#data do
			local  itemStr = string.split(data[i],";")
			if #itemStr > 1 then
				 self.itemRecipeData[itemStr[1]] = tonumber(itemStr[2])
			end			
		end	
	else	
		
		for i,v in ipairs(self.items ) do
		     self.itemRecipeData[v] = 0
		end	 

	end

	----获得等级图标配置
    --local para16 = "a;rank_a.png,rank_a_bg.png,681618|b;rank_b.png,rank_b_bg.png,681617|s;rank_b.png.png,rank_s_bg,png,681619"
	local para16 = CCCommonUtilsForLua:getPropByIdGroup("activity_panel",self.activityId,"para16")
	local picStr = string.split(para16,"|")	

	if #picStr > 0  then
		self.levelPicTbl = {}
       for i = 1, #picStr do
		   local str = string.split(picStr[i],";")
		   if #str > 1 then
			  self.levelPicTbl[str[1]] = string.split(str[2],",")
		   end
	   end
	end
	
end
function FestivalActMakeDumplingsCtr: getLevelPic(score)
	if not self.levelPicTbl then return nil end
	local level = self:getLevel(score)
	if level ~= "" then
	   return self.levelPicTbl[level]
	end
	return nil
end

---表转换成 字符串
function FestivalActMakeDumplingsCtr:convertToRecipeStr(tbl)
	local str = ""
	for k,v in pairs(tbl) do
		str = str.. k..";"..v.."|"
	end
	str = string.sub(str,1,-2)
	return str
end
--获得评分等级
function FestivalActMakeDumplingsCtr:getLevel(score)
	
    score = tonumber(score)
	 local data = self.makeCtr:getData(self.activityId)
	 if data.scoreRule then
		local str = string.split(data.scoreRule,"|")		
		for i = 1, #str do		
			local item = string.split(str[i],";")		
			
			if #item > 1 then				
				local bottom  = tonumber(item[1])
			   local up = tonumber(item[2])			 
				if score >=bottom and score <= up and bottom < up then
					return "a"
				elseif score == bottom and bottom == up then
					return "s" 
					
				end
			end
			
		end
		return "b"
	 end
	 return "" 
	
end 
function FestivalActMakeDumplingsCtr:getAllDonateBum()
	local num = 0
    for k,v in pairs(self.itemRecipeData) do
		num = num + v
	end
	return num
end

-- 添加材料时提示的话    500018  哎哟，不错哟~
-- 材料加多的话   500019  额，这个加的有点多了
--放置材料够多了，不用再加了
--不能再少了

function FestivalActMakeDumplingsCtr:getDonateTip(itemId,type)
	local itemNum = self.itemRecipeData[itemId]
	if type and type == "sub"  then
		if itemNum <= 0 then
		    return "681631"
		else
			return ""
		end	
	end

	local tip = "500018"
	local data = self.makeCtr:getData(self.activityId)
	
	if  self:getAllDonateBum() >= data.maxPro then
		tip = "681630"
	else
		local rateNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para5")) or 45   
  
		if data and data.tblBestTasteToolCnt and data.tblBestTasteToolCnt[itemId] 
			and self.itemRecipeData[itemId] then
			if self.itemRecipeData[itemId] > data.tblBestTasteToolCnt[itemId] then 
				if math.random(1,100) <= rateNum then 
					tip = "500019"
				end
			end
		end

	end	
    return tip
end
---领奖
function FestivalActMakeDumplingsCtr:reqBoxReward(actID)
	FestivalActMakeDumplingRewardCmd.create(actID)
end
function FestivalActMakeDumplingsCtr:parseRewardData(tbl)
    --dump(tbl,"parseRewardData-----")
	local awards = tbl.rewardArray
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end

   	local data = self.makeCtr:getData(self.activityId)
   	data.sendAwardState = 2
    CCSafeNotificationCenter:call("postNotification", self.makeCtr.MakeXXXMainDataMsg) 

end

function FestivalActMakeDumplingsCtr:handleClickMessage( ... )
	-- body
	local fesId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
    require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(fesId, self.activityId)
end

function FestivalActMakeDumplingsCtr:getRedDotNum( actId )
	-- body
	 local data = self.makeCtr:getData(actId)
	 if data then
	 	if data.isFirstOpen or  tonumber(data.totalCakeCnt) > 0 then             
             return 1
        end
	 end

	return 0
end


return FestivalActMakeDumplingsCtr