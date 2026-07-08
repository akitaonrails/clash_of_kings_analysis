
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildTaskModel = class("PVEBuildTaskModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildTaskModel:setAllData(data)
    self.allData = data
    self.buildData = data.buildInfo or {}
    self.taskInfo = self.buildData.taskInfo or {}
    self.taskId = self.taskInfo.taskId or ""
    self.maxTaskNum  = atoi(self.taskInfo.maxTaskNum)
    self.curTaskNum = atoi(self.taskInfo.curTaskNum)
    self.curTaskList = self.taskInfo.curTaskList or {}
    self.userCd = atoi(self.buildData.userCd)
end

function PVEBuildTaskModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

function PVEBuildTaskModel:getItemsArrByString(itemStr)
    local items = {}
    local arr = string.splitNSep(itemStr, "|,")
    for i,v in ipairs(arr) do
        if v[1] == "0" then -- 装备
            local tmp = {itemId=atoi(v[2]), type=5, num=atoi(v[3])}
            table.insert(items, tmp)
        else -- 道具
            local tmp = {itemId=atoi(v[2]), type=0, num=atoi(v[3])}
            table.insert(items, tmp)
        end
	end
    return items
end

function PVEBuildTaskModel:getPveTaskConfig()
    if not self.pveTaskConfig then
       self.pveTaskConfig = luaXmlController:getGroupByKey("luaxml_pve_task_new")
    end
    return  self.pveTaskConfig[self.taskId] or {}
end

function PVEBuildTaskModel:isTaskIdHasGet()
    return table.find(self.curTaskList, function (cur)
        return cur.id == self.taskId
    end)
end

return PVEBuildTaskModel