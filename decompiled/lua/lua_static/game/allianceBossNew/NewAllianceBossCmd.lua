local NewAllianceBossCmd = class('HolyLandCmd')
function NewAllianceBossCmd:ctor()
    
end

function NewAllianceBossCmd:reqSummonMain(id)

	local params = {
        {"uid",CCString:create(tostring(id))}
    }
	utils.requestServer('allianceNewBoss.scheduleInfo', params, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		
		gNotifierCenter:trigger("allianceNewBoss.scheduleInfo",tbl)
		
		
	end )
end
-- 召唤
function NewAllianceBossCmd:reqSummon(id)
	local params = {
        {"uid",CCString:create(tostring(id))}
    }
	utils.requestServer('allianceNewBoss.summon', params, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		
		gNotifierCenter:trigger("allianceNewBoss.summon",tbl)
		
		
	end )
end
-- 预约
function NewAllianceBossCmd:reqReserve(id,scheduleTime)
	 local params = {
      {"uid",CCString:create(tostring(id))},
	  {"scheduleTime", CCInteger:create(tonumber(scheduleTime))}
    }
	utils.requestServer('allianceNewBoss.schedule', params, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		if tonumber(tbl.scheduleTime) == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "",  "取消预约成功")
		else
			CCCommonUtilsForLua:call("flyHint", "", "",  "预约成功")
		end
		
		gNotifierCenter:trigger("allianceNewBoss.schedule",tbl)
		
		
	end )
end

-- 陷阱
function NewAllianceBossCmd:reqTrapInfo(id)
	 local params = {
      {"uid",CCString:create(tostring(id))},
	  
    }
	utils.requestServer('allianceNewBoss.donateInfo', params, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		
		gNotifierCenter:trigger("allianceNewBoss.donateInfo",tbl)
		
		
	end )
end

function NewAllianceBossCmd:reqDonate(id,count)
	 local params = {
       {"uid",CCString:create(tostring(id))},
	   {"count",CCInteger:create(tonumber(count))}
    }
	utils.requestServer('allianceNewBoss.donate', params, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		
		gNotifierCenter:trigger("allianceNewBoss.donate",tbl)
		if tbl.rewardArray then
			local allRewards = {}
			for k, v in pairs(tbl.rewardArray) do
				local vv = v
				if tonumber(v.type) == 10 then
					local data = {
						value = {
							id = "36014112",
							count = v.value,
							rewardAdd = v.value
						},
						type = "7"
					}
					vv = data
				end
			allRewards[#allRewards + 1] = vv
			end
			createTableFlyReward(allRewards,false)
		end
		
	end )
end
-- 活动主界面
function NewAllianceBossCmd:reqBossMainInfo()
	utils.requestServer('allianceNewBoss.bossMainInfo', nil, nil, function ( tbl )
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		
		gNotifierCenter:trigger("allianceNewBoss.bossMainInfo",tbl)
		
		
	end )
end


function NewAllianceBossCmd:reqRank(id)  --当前改名状态
   	 local params = {
       {"uid",CCString:create(tostring(id))},
	  
    }
    
    utils.requestServer('allianceNewBoss.rank', params, nil, function ( tbl )
        
      
        gNotifierCenter:trigger("allianceNewBoss.rank",tbl)
       
       
	end )
end

return NewAllianceBossCmd

