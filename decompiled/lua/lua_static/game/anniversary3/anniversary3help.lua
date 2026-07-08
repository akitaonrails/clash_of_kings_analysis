

local Anniversary3help = {}

 


function Anniversary3help.Assert( c )

	assert(c,"XYLUA ASSERT")
end
-- {
--   "cake_already_taken":0, 蛋糕是否领取
--   "anniversary_array":
--   [
--     {周数据结构}, {周数据结构} ,{周数据结构}
--   ]
-- }

-- //周数据结构
-- {
--   "week_id":87787787,
--   "box_score": 箱子积分,
--   "box_already_taken": [1,0,1,0,0],
--   "task_data":[{主任务数据}, {主任务数据} ,{主任务数据}]
-- }

-- //主任务数据结构
-- {
--   "master_task_id":98435843
--   "task_array":
--   [
--     {
--       "task_id":878789898
--       "task_score":4
--       "task_score_max":20
--     },
--   {
--       "task_id":878789899
--       "task_score":5
--       "task_score_max":10
--     }
--   ]
-- }


--主任务
-- [10:39:32.074][104df1c0][CRI](LUA) $$$ -     "_cok_"              = "-832154134"
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -     "addingTime"         = "1502419176"
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -     "anniversary_array" = {
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -         1 = {
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -             "box_already_taken" = *MAX NESTING*
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -             "box_score"         = "0"
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -             "task_data" = *MAX NESTING*
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -             "week_id"           = "9055501"
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -         }
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -         2 = {
-- [10:39:32.075][104df1c0][CRI](LUA) $$$ -             "box_already_taken" = *MAX NESTING*
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -             "box_score"         = "0"
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -             "task_data" = *MAX NESTING*
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -             "week_id"           = "9055502"
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -         }
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -     }
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -     "cake_already_taken" = "0"
-- [10:39:32.076][104df1c0][CRI](LUA) $$$ -     "curr_week_id"       = "9055502"
-- [10:39:32.093][104df1c0][CRI](LUA) $$$ -     "infoDic" = {
-- [10:39:32.093][104df1c0][CRI](LUA) $$$ -     }

--子任务
 
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -     "box_already_taken" = {
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -     }
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -     "box_score"         = "0"
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -     "task_data" = {
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -         1 = {
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -             "master_task_id" = "9055571"
-- [10:41:47.497][104df1c0][CRI](LUA) $$$ -             "task_array" = *MAX NESTING*
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -         }
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -         2 = {
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -             "master_task_id" = "9055576"
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -             "task_array" = *MAX NESTING*
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -         }
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -     }
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ -     "week_id"           = "9055502"
-- [10:41:47.498][104df1c0][CRI](LUA) $$$ - }

--把网络包数据转为lua数据  主要是把主任务数据改为扁平结构放入数组 方便ui cell使用
function Anniversary3help.cmdDataToLua( cmdPramams )
	
	local xmlData = Anniversary3help.getXmlTaskData()
	Anniversary3help.Assert(xmlData)
	 
	local cmddata = dictToLuaTable(cmdPramams)
	
	dump(cmddata,"Anniversary3help.cmdDataToLua")
	if #cmddata.anniversary_array == 0 then
		MyPrint("XYLUA Error:Anniversary3help.cmdDataToLua len=0" )
		return nil
	end

	local luaData = {}

	luaData.cake_already_taken = cmddata.cake_already_taken

	luaData.weekDataArray4 = {   } --最多四个周数据


	for iWeek,vWeekData in ipairs(cmddata.anniversary_array) do

--dump(vWeekData)
		vWeekData["isActive"]=true --增加一个是否激活变量
		luaData.weekDataArray4[ tonumber(iWeek) ] = vWeekData

		 

		--展开数据
		luaData.weekDataArray4[ tonumber(iWeek) ].taskDataArray={}
		local task_data = luaData.weekDataArray4[ tonumber(iWeek) ].taskDataArray
		
		--新增个解析好的变量 xml_score_array xml_score_array_need 数组 记录5个积分点 
		vWeekData.xml_score_array={}
		vWeekData.xml_score_array_need={}
		vWeekData.xml_box_reward={}
		local itemScoreXmlStr = Anniversary3help.findXmlItem(  vWeekData.week_id, "score_reward")
		local toolItems = CCCommonUtilsForLua:splitString(itemScoreXmlStr, "|")
		Anniversary3help.Assert(#toolItems == 5)
        for i=1,#toolItems do
            local curTool = toolItems[i]
            local item = CCCommonUtilsForLua:splitString(curTool, ";")
            Anniversary3help.Assert(#item == 2)

            vWeekData.xml_score_array_need[i ] = tonumber(item[1]) --每个箱子需要多少积分才能领取
            if i== 1 then
            	vWeekData.xml_score_array[i ] = tonumber(item[1]) 
            else
            	vWeekData.xml_score_array[i ] = tonumber(item[1]) +vWeekData.xml_score_array[i -1]
            end
            vWeekData.xml_box_reward[i] = item[2]
         end

		for iMainTask, vMainTaskData in ipairs(vWeekData.task_data) do
			Anniversary3help.Assert(vMainTaskData.master_task_id)
			--添加主任务
			task_data[#task_data+1] = {  ["isMain"]=true,["task_data"]= vMainTaskData.master_task_id, ["xmlData"]=xmlData[ vMainTaskData.master_task_id ] } 
			
			--添加子任务

			--对子任务按master排序
			table.sort(vMainTaskData.task_array, function(a,b)
				local xmlDataA = xmlData[ a.task_id ]
				local xmlDataB = xmlData[ b.task_id ]
			 return tonumber(xmlDataA.master)<tonumber(xmlDataB.master) 
			 end 
			 )

			for iChildTask ,vChildData in ipairs(vMainTaskData.task_array) do
				local index = #task_data+1
				 --luaData.cake_already_taken =1 已经领取
				task_data[index] = { ["cake"]=luaData.cake_already_taken, ["isMain"]=false,["task_data"]= vChildData, ["xmlData"]=xmlData[ vChildData.task_id ] } 
			end
		end

		
	end
	--最后一个数据是当前激活的
	luaData.weekDataArray4[#luaData.weekDataArray4]["isActive"]=true
	
	return luaData
end

--跳转辅助函数
function Anniversary3help.jumpTo( gotype ,go)

	MyPrint("XYLUA:jumpTo ", gotype,go)
	CCCommonUtilsForLua.jumpToTarget(gotype, go)
end
 

function Anniversary3help.idxToXmlID( nIdx )
	-- body
	local ttt = 
	{
	[1] = "9055501",
	[2] = "9055502",
	-- [3] = "9055503",
	-- [4] = "9055504",
	 
	}
	Anniversary3help.Assert(nIdx>=1 and nIdx <=4)
	return ttt[nIdx]
	
end
function Anniversary3help.findXmlItem( itemId, childItemName )
        return CCCommonUtilsForLua:call("getPropById", itemId, childItemName)
end

--获取xml 任务数据
local xmlData = nil
function Anniversary3help.getXmlTaskData(  )
	-- body
	if xmlData == nil then

		xmlData= CCCommonUtilsForLua:getGroupByKey("3th_anniversary")
		
		if xmlData == nil then
			MyPrint("XYLUA: Error Anniversary3help.getXmlTaskData 3th_anniversary group not find " )
			return {}
		end 

	end

	return xmlData
end

 

return Anniversary3help
