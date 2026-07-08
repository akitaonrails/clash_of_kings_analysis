

RevengeListController = class("RevengeListController")

function RevengeListController:ctor ()
	MyPrint('RevengeListController:ctor')
	self.dataArr = {}
end

function RevengeListController:requestData ()
    Drequire("game.city.RevengeListCmd")("info"):send()
    
	-- self:refreshFromData(dict) -- test
end

--收到网络数据刷新ui
--[[
cmdData {
	dataArr:[  // 所有天的数据
		{
			tasks:[  // 一天的任务
				{
					task_id,
					claimed, // int 0 未领 1 已领
					target_num, // int 目标数量
					finish_num, // int 已完成数量
				}
				, ...
			]
		}
		, ...
	]
}
]]
function RevengeListController:refreshFromData (params)
	dump(params, 'RevengeListController:refreshFromData')
	self.dataArr = {}
	for k, v in pairs(params.attackedInfo) do
		v.wood = tonumber(v.wood)
		v.food = tonumber(v.food)
		v.iron = tonumber(v.iron)
		v.stone = tonumber(v.stone)
		v.civilizationCrystal = tonumber(v.civilizationCrystal)
		v.hurt = tonumber(v.hurt)
		v.dead = tonumber(v.dead)
		v.picVer = tonumber(v.picVer)
		table.insert(self.dataArr, v)
	end

	-- test
	-- self.dataArr = {
	-- 	all = {
	-- 		{
	-- 			uid = 1,
	-- 			uname = 'uname1',
	-- 			wood = 1,
	-- 			food = 2,
	-- 			iron = 3,
	-- 			silver = 4,
	-- 			injured = 100,
	-- 			dead = 101,
	-- 			stone = 999,
	-- 			pic = 'g044',
	-- 			picVer = 1000002},
	-- 		{
	-- 			uid = 2,
	-- 			uname = 'uname2',
	-- 			wood = 1,
	-- 			food = 2,
	-- 			iron = 3,
	-- 			silver = 4,
	-- 			injured = 0,
	-- 			dead = 0,
	-- 			stone = 999,
	-- 			pic = 'g050',
	-- 			picVer = 0},
	-- 		{
	-- 			uid = 3,
	-- 			uname = 'uname3',
	-- 			wood = 1,
	-- 			food = 2,
	-- 			iron = 3,
	-- 			silver = 4,
	-- 			injured = 0,
	-- 			dead = 0,
	-- 			stone = 0,
	-- 			pic = 'g044',
	-- 			picVer = 1000002}
	-- 	}
	-- }
	-- self.dataArr = self.dataArr.all

	if not self.dataArr then
		MyPrint("RevengeListView:refreshFromData parse dataArr error")
		return
	end

	-- sort
	-- table.sort(self.dataArr, function(a, b)
	-- 	return tonumber(a.time) > tonumber(a.time)
	-- end)

end

function RevengeListController:getDataByTaskId (taskId)
	taskId = tostring(taskId)
	for day, dayData in pairs(self.dataArr) do
		for k, task in pairs(dayData.tasks) do
			if task.task_id == taskId then
				return task
			end
		end
	end
end

return RevengeListController

