--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            数据模块                                          *
 *                   仅用来存储战场外活动数据，如报名界面所使用的数据和活动阶段信息                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 * Functions:                                                                                  *
 *   getRewardData      -- 获取奖励数据                                                          *
 *   getCurStateEndTime -- 获取当前阶段结束时间戳                                                  *
 *   updateDataFromNet  -- 更新数据，数据源来资源服务器数据包                                        *
 *   getSignUpData      -- 获取当前报名的时间阶段选择信息                                           *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarModel = class("DBTerritorialWarModel")

--[[********************************************************************************************
 * getRewardData -- 获取奖励数据                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarModel:getRewardData()
    if self.rewardData ~= nil then 
        for _, v in pairs(self.rewardData) do
            v.open = false
        end
        self.rewardData[#self.rewardData].open = true
    end
    return self.rewardData
end

--[[********************************************************************************************
 * getCurStateEndTime -- 获取当前阶段结束时间戳                                                    *
 * updateDataFromNet 得到的数据包会包含 当前阶段 和 下一个阶段 的结束时间                              *
 * 此接口会根据本地时间戳 和 当前阶段 结束时间戳 进行对比，如果时间已过，则返回下一个阶段的结束时间            *
 * 防止出现在时间倒计时显示或计算时，出现阶段结束边界值问题                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarModel:getCurStateEndTime()
    if self.curEndTime == nil then 
        return self.endTime
    end
    if  self.curEndTime <= getTimeStamp() then 
        return self.nextEndTime - getTimeStamp() 
    end
    return self.curEndTime - getTimeStamp()
end

--[[********************************************************************************************
 * updateDataFromNet  -- 更新数据，数据源来资源服务器数据包                                          *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       data -- 网络请求得到的数据包                                                             *
 *                                                                                             *
 * 数据字段：                                                                                    *
 *        winReward      String   赢的奖励                                                       *
 *        loseReward     String   输的奖励                                                       *
 *        name           string   报名的玩家名字                                                  *
 *        endTime        long     当前状态结束时间 毫秒                                            *
 *        setStatu       boolean  true表示设置了r4可以报名                                         *
 *        fightTime      String   战斗持续时间  单位分 "50"                                        *
 *        signTimes      String   战场开始时间 "1|0;2|6;3|8;4|16"                                 *
 *        signGroup      int      -1表示没有报名，其他表示报名具体组                                 *
 *        statu          int      活动状态0空闲 1报名 2匹配 3战斗 4发奖                              *
 *        isSignUp       boolean  是否报名                                                       *
 *        isMiss         boolean  是否轮空 匹配阶段该联盟未匹配到对手                                 *
 *        fightStartTime long     所选战斗场次开始时间戳                                           *
 *        fightEndTime   long     所选战斗场次结束时间戳                                           *
 *        fightpower     long     联盟战斗力                                                     *
 *        winCount       int      赢次数                                                        *
 *        side           int      所属阵营 0表示没分配，1表示左边，2表示右边，这个值只有匹配完成后才有值  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarModel:updateDataFromNet(data)
    local signTimes = string.split(data.signTimes, "|")
    self.signUpData = {}

    for _, v in pairs(signTimes) do
        local t         = string.split(v, ";")
        local tdata     = {}
        tdata.id        = tonumber(t[1])
        
        ------------------ startTime ------------------
        local startNum  = tonumber(t[2]*3600)
        tdata.startTime = ""
        if startNum < 3600 then 
            tdata.startTime = "00:"
        end
        tdata.startTime = tdata.startTime .. CC_SECTOA(startNum)

        ------------------ endTime ------------------
        local endNum  = tonumber(t[2]*3600+tonumber(data.fightTime)*60)
        tdata.endTime = ""
        if endNum < 3600 then 
            tdata.endTime = "00:" 
        end
        tdata.endTime = tdata.endTime .. CC_SECTOA(endNum)

        ------------------ insert ------------------
        table.insert(self.signUpData, tdata)
    end

    self:updateSignUpData( tonumber(data.signGroup), data.name )

    self.isBattleOver   = false
    self.isBattleOver   = data.isBattleOver == "1"
    self.setStatu       = data.setStatu     == "1"
    self.isSignUp       = data.isSignUp     == "1" --是否报名
    self.isMiss         = data.isMiss       == "1" --是否轮空
    self.state          = tonumber( data.statu          )
    self.signGroup      = tonumber( data.signGroup      )
    self.endTime        = tonumber( data.endTime        ) / 1000 - getTimeStamp() --该变量遗弃
    self.curEndTime     = tonumber( data.endTime        ) / 1000
    self.nextEndTime    = tonumber( data.nextEndTime    ) / 1000 
    self.fightStartTime = tonumber( data.fightStartTime ) / 1000
    self.fightEndTime   = tonumber( data.fightEndTime   ) / 1000

    --处理奖励信息，默认为配表数据没有问题，不做双线数据数量对比
    self.rewardData   = {}
    local winrs       = string.split(data.winReward,"|")
    local losers      = string.split(data.loseReward,"|")

    --对战双方联盟信息
    self.ownerAllianceInfo = data.ownerAllianceInfo
    self.enemyAllianceInfo = data.enemyAllianceInfo

    for index, value in ipairs(winrs) do
        local r       = {}
        local tr      = string.split(value, ";")
        r.title       = tr[1]
        local ss      = string.split(r.title, "-")
        r.minScore    = ss[1]
        r.maxScore    = ss[2]
        r.rewardidV   = tr[2]
        local lr      = string.split(losers[index], ";")
        r.rewardidF   = lr[2]
        r.open        = false
        table.insert(self.rewardData, r)
    end
end

--[[********************************************************************************************
 * updateSignUpData -- 更新选中的时间阶段数据                                                      *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       signGroup -- 选中的组编号，即数组下标                                                     *
 *       nickname  -- 当前选中此操作的玩家的昵称                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarModel:updateSignUpData(signGroup, nickname)
    self.signGroup = tonumber(signGroup)
    if signGroup ~= -1 then 
        for _, v in pairs(self.signUpData) do
            v.selected = false
        end
        self.signUpData[signGroup].selected = true
        self.signUpData[signGroup].playerName = nickname
    end
end

--[[********************************************************************************************
 * getSignUpData -- 获取当前报名的时间阶段选择信息                                                  *
 * 先调用 updateSignUpData，-1 参数会将选择状态清除，并防止重新生成返回数据                             *
 *                                                                                             *
 * OUTPUT:  返回整理后的时间选择阶段信息                                                            *
 *=============================================================================================]]
function DBTerritorialWarModel:getSignUpData()
    self:updateSignUpData(-1)
    return self.signUpData
end

return DBTerritorialWarModel