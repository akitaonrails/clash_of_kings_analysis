
local superClass = require("game.RedDotMgr.RedDotMgr")
local AlchemyWorkShopRedDotMgr = class("AlchemyWorkShopRedDotMgr",superClass)

local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local _instances = nil
function AlchemyWorkShopRedDotMgr.getInstance()
    if _instances == nil then
        _instances = AlchemyWorkShopRedDotMgr.new("alchemyWorkShop")
        guiCommonGlobal.controllerAutoPurge(_instances)
    end
    return _instances
end

function AlchemyWorkShopRedDotMgr:reset(  )
    superClass.reset(self)
    
    self.m_data = {}
    self.m_dotKeys = {"_alchemyWorkHouseRwd", "_alchemyWorkShopRwd"}
    self.recPic = ""
end

function AlchemyWorkShopRedDotMgr:getDotKeys()
    return self.m_dotKeys
end

function AlchemyWorkShopRedDotMgr:_alchemyWorkHouseRwd(  )
    local recPic = self:getQueueHouseRwd()
    self.recPic = recPic
    local count = string.isNilOrEmpty(recPic) and 0 or 1
    return count
end

function AlchemyWorkShopRedDotMgr:_alchemyWorkShopRwd()
    local count = AwsCtl:getQueueFinishCount()
    return count
end

function AlchemyWorkShopRedDotMgr:_checkActHasRedDots(oneKey)
    local function checkRedDotByKey(v)
        local red_cnt = self[v](self)
        if red_cnt > 0 then
            self:addDot(v, true)
        else
            self:removeDot(v,true)
        end
    end

    local dotkeys = self:getDotKeys()
    if not string.isNilOrEmpty(oneKey) then
        checkRedDotByKey(oneKey)
    else
        for _,v in ipairs(dotkeys) do
            checkRedDotByKey(v)
        end
    end
end

function AlchemyWorkShopRedDotMgr:checkActHasRedDots(  )
    local openState = require("game.workShop.AlchemyHouseController").getInstance():checkOpen()
    if openState and not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_formula_open") 
        and table.isNilOrEmpty(self.m_data) then
        AwsCtl:reqGetData()
    else
        self:_checkActHasRedDots()
    end
end

function AlchemyWorkShopRedDotMgr:cleanRedDotArr(  )
    self.m_redDotArr = {}
end

function AlchemyWorkShopRedDotMgr:syncData( key, tbl )
    if key ~= self:getInfoCmd() then
        return
    end

    self.m_data[key] = tbl
    self:_checkActHasRedDots()
end

function AlchemyWorkShopRedDotMgr:getInfoCmd()
    return "aw_formula.getData"
end

function AlchemyWorkShopRedDotMgr:getQueueHouseRwd()
    local recPic = ""
    local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
    local tqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_MATE)
    local tqInfo = queueInfos[tqid]
    local function getRecPic(str, info)
        local allIdStr = info:getProperty("allId")
        if string.isNilOrEmpty(allIdStr) then return str end
        local allIds = splitString(allIdStr, ";")
        for _, value in pairs(allIds) do
            str = CCCommonUtilsForLua:call("getIcon", value)
            break
        end
        return str
    end

    if tqid ~= QID_MAX and tqInfo then
        local tpara = tqInfo:getProperty("para")
        if tpara > 0 then
            recPic = getRecPic(recPic, tqInfo)
        end
    end
   
    local qid = QueueController:call("getCanRecQidByType", QueueType.TYPE_MATE)
    local qInfo = queueInfos[qid]
    if qid ~= QID_MAX and qInfo then
       recPic = getRecPic(recPic, qInfo)
    end
    
    return recPic
end

return AlchemyWorkShopRedDotMgr