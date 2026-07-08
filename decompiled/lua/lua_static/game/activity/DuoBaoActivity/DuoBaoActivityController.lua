DuoBaoLiBaoTooMuchMsg = "DuoBao_LiBaoTooMuchMsg"
-----------------------------打开活动界面---------------------------------------
DuoBaoDataBackMsg = "DuoBao_data_back_msg"
local DuoBaoDataCmd = class("DuoBaoDataCmd", LuaCommandBase)
function DuoBaoDataCmd.create()
    local ret = DuoBaoDataCmd.new()
    ret:initWithName("winsupergift.info")
    return ret
end

function DuoBaoDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
    	self.callbackFun(tbl)
    end
    return true
end


-----------------------------往期开奖---------------------------------------
DuoBaoPastLotteryDataBackMsg = "DuoBaoPastLottery_data_back_msg"
local DuoBaoPastLotteryDataCmd = class("DuoBaoPastLotteryDataCmd", LuaCommandBase)
function DuoBaoPastLotteryDataCmd.create()
    local ret = DuoBaoPastLotteryDataCmd.new()
    ret:initWithName("winsupergift.winner")
    return ret
end

function DuoBaoPastLotteryDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end


-----------------------------购买记录---------------------------------------
DuoBaoBuyRecordDataBackMsg = "DuoBaoBuyRecord_data_back_msg"
local DuoBaoBuyRecordDataCmd = class("DuoBaoBuyRecordDataCmd", LuaCommandBase)
function DuoBaoBuyRecordDataCmd.create()
    local ret = DuoBaoBuyRecordDataCmd.new()
    ret:initWithName("winsupergift.buyrecord")
    return ret
end

function DuoBaoBuyRecordDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end
------------------------------------------------------------------------------


DuoBaoActivityController = class("DuoBaoActivityController")


function DuoBaoActivityController:ctor()
    -- dump("DuoBaoActivityController:ctor+++")

end

-- "processLiBaoTooMuch+++" = {
--     "addPoint"  = "1"
--     "pointList" = {
--         1 = {
--             "point" = "1"
--             "turn"  = "1"
--         }
--     }
-- }
function DuoBaoActivityController:processLiBaoTooMuch(dict)
    local data = dictToLuaTable(dict)
    -- dump(data, "processLiBaoTooMuch+++")
    -- 176372=您本次购买幸运礼包，增加了{0}点幸运值，幸运值分配如下：
    -- 176373=第{0}期，幸运值：{1}
    self.duoBaoLiBaoTooMuchTip = ""
    if data.addPoint and data.pointList then 
        self.duoBaoLiBaoTooMuchTip = getLang("176372", data.addPoint).."\n"
        for k, v in pairs(data.pointList) do
            self.duoBaoLiBaoTooMuchTip = self.duoBaoLiBaoTooMuchTip..getLang("176373", v.turn, v.point).."\n"
        end
    end
    CCSafeNotificationCenter:postNotification(DuoBaoLiBaoTooMuchMsg)
end

-- {
--     "k1" = "12458"
--     "k2" = "176363"
--     "k3" = "762253;1|762254;10|762255;50"  --礼包id;积分
--     "k4" = "12460"
--     "k5" = "12459"
--     "k6" = "0.6"
-- }
function DuoBaoActivityController:initItemConfig(dict)
    self.libaoScoresTbl = {} --礼包-对应的积分
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "DuoBaoActivityController:initItemConfig+++")
    if tbl.k3 and tbl.k3 ~= "" then
        local scores = string.split(tbl.k3, "|")
        local libaoRowItems = {}
        if scores and #scores > 0 then 
            for k,v in pairs(scores) do 
                if v and v ~= "" then 
                    local oneScore = string.split(v, ";")--762253;1
                    if oneScore and #oneScore >= 2 then 
                        local item = {}
                        item.libaoId = oneScore[1]
                        item.libaoScore = oneScore[2]
                        libaoRowItems[#libaoRowItems+1] = item
                        if #libaoRowItems == 3 then
                            self.libaoScoresTbl[#self.libaoScoresTbl+1] = libaoRowItems
                            libaoRowItems = {}
                        end 
                    end
                end
            end
        end
        if #libaoRowItems > 0 then 
            self.libaoScoresTbl[#self.libaoScoresTbl+1] = libaoRowItems
        end
    end
    -- dump(self.libaoScoresTbl, "DuoBaoActivityController:initItemConfig2+++")
end

function DuoBaoActivityController:pullDuoBaoData( )
	-- dump("DuoBaoActivityController:pullDuoBaoData+++")
	local function callbackFunK( tbl )
		self:processDuoBaoData(tbl)
	end 
	local cmd = DuoBaoDataCmd.create()
	cmd.callbackFun = callbackFunK
    cmd:send()
end

--     "item"       = "212068;200301;200331;200311;200
--     "nowPt"      = "0" 
--     "num"        = "5;25;25;25;25" --item+num
--     "scrPt"      = "500" --scrPt+nowPt
--     "turn"       = "1" 
-- }
function DuoBaoActivityController:processDuoBaoData( tbl )
	-- dump(tbl, "DuoBaoActivityController:processDuoBaoData+++")
    if not tbl then 
        -- dump("error+++82")
        return 
    end
    self.duoBaoDataTbl = tbl
    self.rewardsItemIdTbl = string.split(tbl.item,";")
    self.rewardsItemCntTbl = string.split(tbl.num,";")
    self.nowPt = tonumber(tbl.nowPt)
    self.destPt = tonumber(tbl.scrPt)
    self.curTurn = tbl.turn
    self.nowRate = 0
    if tbl.rate then
        self.nowRate = tonumber(tbl.rate) * 100
    end
    local rowItems = {}
    self.rewardsItemTbl = {}
    if self.rewardsItemIdTbl and self.rewardsItemCntTbl 
        and #self.rewardsItemIdTbl > 0 and #self.rewardsItemCntTbl > 0 then
        for k,itemId in pairs(self.rewardsItemIdTbl) do
            local itemCnt = self.rewardsItemCntTbl[k]
            if itemId and itemCnt then
                local item = {}
                item.id = itemId
                item.num = itemCnt
                rowItems[#rowItems+1] = item
                if #rowItems == 4 then
                    self.rewardsItemTbl[#self.rewardsItemTbl+1] = rowItems
                    rowItems = {}
                end 
            end
        end
        if #rowItems > 0 then 
            self.rewardsItemTbl[#self.rewardsItemTbl+1] = rowItems
        end
    end
    -- dump(tbl, "DuoBaoActivityController:processDuoBaoData2+++")
    CCSafeNotificationCenter:postNotification(DuoBaoDataBackMsg)
end

function DuoBaoActivityController:pullPastLotteryData( )
    -- dump("DuoBaoActivityController:pullDuoBaoPastLotteryData+++")
    local function callbackFunK( tbl )
        self:processPastLotteryData(tbl)
    end 
    local cmd = DuoBaoPastLotteryDataCmd.create()
    cmd.callbackFun = callbackFunK
    cmd:send()
end

 --     "winList" = {
 --         1 = {
 --             "name"  = "上官隨風"
 --             "pic"   = "g024"
 --             "point" = "300"
 --             "rate"  = "0.6"
 --             "time"  = "1526904449
 --             "turn"  = "1"
 --         }
 --     }
 -- }
function DuoBaoActivityController:processPastLotteryData( tbl )
   -- dump(tbl, "DuoBaoActivityController:processPastLotteryData+++")
    if not tbl then 
        -- dump("error+++136")
        return 
    end

    self.pastLotteryTbl = {}
    if tbl.winList then 
        self.pastLotteryTbl = tbl.winList
    end
    CCSafeNotificationCenter:postNotification(DuoBaoPastLotteryDataBackMsg)
end

function DuoBaoActivityController:pullBuyRecordData( )
    -- dump("DuoBaoActivityController:pullBuyRecordData+++")
    local function callbackFunK( tbl )
        self:processBuyRecordData(tbl)
    end 
    local cmd = DuoBaoBuyRecordDataCmd.create()
    cmd.callbackFun = callbackFunK
    cmd:send()
end

 --     "buyHistory" = {
 --         1 = {
 --             "point" = "1"
 --             "rate"  = "0"
 --             "state" = "0" 
 --             "time"  = "0"
 --             "turn"  = "1"
 --         }
 --     }
 --     "infoDic" = {
 --     }
 --     "name"       = "xjh006"
 --     "pic"        = "g044"
 -- }
 -- turn:int   第几轮
 --        point:int   点数
 --        rate:double 中奖率
 --        time:long   抽奖时间（没开奖为0）
 --        state:int   抽奖状态（0-没开奖，1-中奖，2-未中奖）
function DuoBaoActivityController:processBuyRecordData( tbl )
    -- dump(tbl, "DuoBaoActivityController:processBuyRecordData+++")
    if not tbl then 
        -- dump("error+++156")
        return 
    end
    self.buyRecordTbl = {}
    if tbl.buyHistory then 
        self.buyRecordTbl = tbl.buyHistory
    end
    self.myName = tbl.name
    self.myHeadPic = tbl.pic
    CCSafeNotificationCenter:postNotification(DuoBaoBuyRecordDataBackMsg)
end

return DuoBaoActivityController


