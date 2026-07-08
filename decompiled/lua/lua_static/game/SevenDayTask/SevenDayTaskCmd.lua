

local SevenDayTaskCmd = class("SevenDayTaskCmd")

function SevenDayTaskCmd:create(ctl)
    local cmd = SevenDayTaskCmd.new()
    cmd.ctl = ctl
    return cmd
end

-- 协议1：new_seven_days.data
-- 无入参

-- 返回
-- {
-- 	regTime long 玩家的注册时间

-- 	task_arr	jsonArray
-- 		id 		string 任务id
-- 		process	int    任务进度
-- 		state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
-- }
function SevenDayTaskCmd:reqData(isInit)

    if isCrossServerNow() then
		return
	end
    utils.requestServer("new_seven_days.data", nil, nil, function ( tbl )
        if self.ctl then 
            --调用控制器对应接口
            if isInit then 
                self.ctl:initNetData(tbl)
            else
                self.ctl:updateNetData(tbl)
            end
        end
	end , false, nil, function ( tbl )
        if tbl.errorCode ~= "E100174" then 
            LuaController:flyHint("", "", getLang(tbl.errorCode))
        end
    end)
end

-- 协议3 ：new_seven_days.allreceive

-- 无入参

-- 返回
-- {
-- 	1.finishState int 最后奖励领取标识 0、未完成 1、完成未领奖 2、已领奖
-- 	2.rewards JsonArray	奖励返回信息
-- }
--领取英雄奖励
function SevenDayTaskCmd:reqGetHeroReward()
    utils.requestServer("new_seven_days.allreceive", nil, nil, function ( tbl )
        if self.ctl then 
            --调用控制器对应接口
            self.ctl:onGetHeroReward(tbl)
        end
	end )
end

--领取任务奖励
function SevenDayTaskCmd:reqGetTaskReward(id)
    utils.requestServer("new_seven_days.receive",{{"taskId",CCString:create(id)}} , nil, function ( tbl )
        if self.ctl then 
            --调用控制器对应接口
            self.ctl:onTaskGetReward(tbl)
        end
	end )
end

return SevenDayTaskCmd