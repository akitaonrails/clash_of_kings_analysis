----------------
--昔日巨龙王者ctr
----------------

local FestivalActDragonCtr = class("FestivalActDragonCtr")
local FestivalActDragonFindCmd = class("FestivalActDragonFindCmd",LuaCommandBase)
function FestivalActDragonFindCmd.create(serverId,x,y,callbackError)
	local ret = FestivalActDragonFindCmd.new()
	ret:initWithName("oldDragon.search")
	ret:putParam("serverId", CCString:create(serverId))
    ret:putParam("x", CCInteger:create(x))
    ret:putParam("y", CCInteger:create(y))
    ret.callbackError = callbackError
	ret:send() 
end

function FestivalActDragonFindCmd:handleReceive( dict )
     local tbl = self:parseMsg(dict)
    
    if type(tbl) == "boolean" then
        if self.callbackError then
            self.callbackError()
        end
        return tbl
    end
    FestivalActDragonCtr.getInstance():parseFindData(tbl)   
    return true
end




-------------------------------- cmd end --------------------------------
local  FestivalActDragonCtrInstance = nil

local FestivalActDragonCtrInstance = FestivalActDragonCtrInstance or nil
function FestivalActDragonCtr.getInstance()
	if FestivalActDragonCtrInstance == nil then
		FestivalActDragonCtrInstance = FestivalActDragonCtr.new()
	end
	return FestivalActDragonCtrInstance
end

function FestivalActDragonCtr:ctor()
  
end

function FestivalActDragonCtr:reqData()
    utils.requestServer( 'oldDragon.data', 
    {}, nil, function ( tbl )
          self:parseData(tbl)
   
    end )
end

function FestivalActDragonCtr:parseData(tbl)
	--dump(tbl,"FestivalActDragonCtr:parseData-----")
   
    if tbl.selfRank and tbl.selfScore and tbl.otherScore then
        self.findData = {selfRank = tonumber(tbl.selfRank),selfScore = tonumber(tbl.selfScore),otherScore = tonumber(tbl.otherScore)}
    end
    ---获奖记录
    self.notice  = {}
    if tbl.showInfo then
        if #tbl.showInfo > 0 then
            for i, v in ipairs(tbl.showInfo) do
                local nameStr = v.name
                local itemStr = getLang(CCCommonUtilsForLua:call("getPropById",v.itemId, "name")).."x"..v.num
                local data = {name = nameStr,num = v.num,time = tonumber(v.time)}
                table.insert(self.notice,data)
            end
            table.sort( self.notice, function (a,b)
                return a.time > b.time
            end)
        end
    end
    if tbl.itemNum then
        self.itemNum = tonumber(tbl.itemNum)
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
            reward.id = tonumber(v.id)
            reward.displayDesc = type == 1 and (v.score*100).."%"  or nil
            reward.reward = v.rewardId
            reward.index = i
            reward.target = tonumber(v.score)
            reward.gained = v.hasGet == "2"
            
            table.insert(data.award,reward)
        end
        table.sort( data.award,function ( a,b )
            return a.index < b.index
         end)

        return data
	end
    if tbl.allBoxInfo and tbl.allScore and tbl.totalScore then
        local pro = tonumber(tbl.allScore) / tonumber(tbl.totalScore)
	       self.scoreData[2] = createScoreData(pro,tbl.allBoxInfo,1)
	end
    if tbl.searchNum and tbl.palyerBoxInfo then
         self.scoreData[1] = createScoreData(tbl.searchNum,tbl.palyerBoxInfo,0)
    end


   CCSafeNotificationCenter:postNotification("FestivalActDragon_refresh")
  
end

---领奖  0 个人寻找王者的进度条宝箱   1：昔日王者献礼的全服进度条宝箱
function FestivalActDragonCtr:reqReward(type,id,index)

    utils.requestServer( 'oldDragon.reward', 
            {{"type",CCInteger:create(type)},{"id",CCInteger:create(id)}}, nil, function ( tbl )
           
            self:parseRewardData(tbl,index)
            CCSafeNotificationCenter:postNotification("FestivalActDragon_refresh")
        end )

end

function FestivalActDragonCtr:parseRewardData(tbl,index)
   -- dump(tbl,"parseRewardData------",10)
  
   	if tbl.rewardArray and #tbl.rewardArray > 0 then
   		createTableFlyReward(tbl.rewardArray )
    end  
    if index then
      --  --更新宝箱进度状态
        local tag = tbl.infoDic.type == 0 and 1 or 2
        if self.scoreData[tag] and self.scoreData[tag].award[index] then
            self.scoreData[tag].award[index].gained = true
        end
       
    end

    CCSafeNotificationCenter:postNotification("FestivalActDragon_refresh")
end

---寻找
function FestivalActDragonCtr:reqFind( serverId,x,y,callbackError)
	-- body
    FestivalActDragonFindCmd.create(serverId,x,y,callbackError)
    -- utils.requestServer( 'oldDragon.search', 
    --         {{"serverId",CCString:create(serverId)},{"x",CCInteger:create(x)},{"y",CCInteger:create(y)}}, nil, function ( tbl )
    --          self:parseFindData()
    --     end )
end
function FestivalActDragonCtr:parseFindData(tbl)
    --dump(tbl,"FestivalActfind-----")
    if tbl.result and tbl.name then
        local tip = tbl.result  == "0" and getLang("52044929",tbl.name) or getLang("52044924")
        LuaController:flyHint("","",tip)
        if tbl.result  == "1" then
            self.scoreData[1].pro =  self.scoreData[1].pro + 1
        end
    end
        --更新进度 dialogid 
        CCSafeNotificationCenter:postNotification("FestivalActDragon_refresh")
end
--捐献荣誉币
function FestivalActDragonCtr:reqDonate()
	-- body

    utils.requestServer( 'oldDragon.bestow', 
            {}, nil, function ( tbl )
           -- dump(tbl,"reqDonate-----")
            self.itemNum =  tonumber(tbl.itemNum)
            LuaController:flyHint("","",getLang("52044926"))
            self:reqData()
        end )
end

---请求排行榜信息
function FestivalActDragonCtr:requestRankInfo( rankKey,selfId,rankType)
	utils.requestServer( 'syncRank.info', { 
        {"rankKey",CCString:create(rankKey)},
        {"selfId",CCString:create(selfId)},
        {"rankType",CCString:create(rankType)},}, nil, function ( tbl )
        self.rankData = {rankList = {},curPage = 0,maxPage = 0,selfrank = 0}
        self:parseRankData(tbl)
	end )
end
--请求分页信息
function FestivalActDragonCtr:requestRankPage( rankKey,selfId,rankType,page)
	utils.requestServer( 'syncRank.page', { 
        {"rankKey",CCString:create(rankKey)},
        {"selfId",CCString:create(selfId)},
        {"rankType",CCString:create(rankType)},
        {"page",CCInteger:create(page)}}, nil, function ( tbl )
           self:parseRankData(tbl)
	end )
end
function FestivalActDragonCtr:parseRankData(tbl)
    --dump(tbl,"parseRankData-----",10)
    if tbl.selfrank then
        self.rankData.selfRank = tbl.selfrank.rank
    end
    if tbl.pagenum then
        self.rankData.maxPage = tonumber(tbl.pagenum)
    end
    if tbl.infoDic.page then
        self.rankData.curPage = tonumber(tbl.infoDic.page )
    end
    if tbl.pageSize then
        self.rankData.pageSize = atoi(tbl.pageSize)
    end
    if tbl.rank and #tbl.rank > 0 then
       for i, v in ipairs(tbl.rank) do
           local data = {id = v.id,sid = v.sid,score = v.score,rank = tonumber(v.rank),uinfo = v.u_info}
           table.insert(self.rankData.rankList,data)
           if i == #tbl.rank then
              data.requestNextPage = function (index)
                   if index ==  #self.rankData.rankList  and (self.rankData.curPage + 1 )< self.rankData.maxPage then
                      self:requestRankPage(tbl.infoDic.rankKey,tbl.infoDic.selfId,tbl.infoDic.rankType,self.rankData.curPage + 1)
                   end
              end
           end
       end
        
    end

    CCSafeNotificationCenter:postNotification("FestivalActDragonRank_refresh")

end
function FestivalActDragonCtr:clearRankData()
    self.rankData = {}
end
function FestivalActDragonCtr:getRedDotNum( actId )
	-- body
   
	return 0
end




return FestivalActDragonCtr