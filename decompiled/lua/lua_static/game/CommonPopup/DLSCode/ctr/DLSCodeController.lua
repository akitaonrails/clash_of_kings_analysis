DLSCodeController = class("DLSCodeController")

local _instance = nil
local ccud = cc.UserDefault:getInstance()

DLSCodeRedKey = "DLSCodeRedTime_"

function DLSCodeController.getInstance()
    if _instance == nil then
        _instance = DLSCodeController.new();
        _instance:init()
    end
    return _instance;
end

function DLSCodeController.purge()
	_instance = nil
end



function DLSCodeController:init()
    CCLoadSprite:call("loadDynamicResourceByName", "DLSCode_face")
	-- body
	local DLSCodeModel = require('game.CommonPopup.DLSCode.model.DLSCodeModel')
    local DLSCodeConfigModel = require('game.CommonPopup.DLSCode.model.DLSCodeConfigModel')
    local DLSCodeCmd = require('game.CommonPopup.DLSCode.model.DLSCodeCmd')

    self.m_dLSCodeModel = DLSCodeModel:create()
    self.m_dLSCodeConfigModel = DLSCodeConfigModel:create()
    self.m_dLSCodeCmd = DLSCodeCmd:create()

    self.m_getData = false
	
end

function DLSCodeController:addKnight(nKnightId)
	
end
function DLSCodeController:getModel()
    -- pet list
    return self.m_dLSCodeModel
end

function DLSCodeController:getConfigModel()
    -- pet config
    return self.m_dLSCodeConfigModel
end

function DLSCodeController:getCmdManager()
    -- pet cmd
    return self.m_dLSCodeCmd
end

function DLSCodeController:setIsGetData()
    -- pet cmd
    self.m_getData = true
end

function DLSCodeController:getIsGetData()
    -- pet cmd
    return self.m_getData 
end

function DLSCodeController:getModelByIdx(idx)
    if #self.m_dLSCodeModel._data.bookArr >= idx then
        return self.m_dLSCodeModel._data.bookArr[idx]
    end
end
function DLSCodeController:refreshBook(book)
    for i = 1, #self.m_dLSCodeModel._data.bookArr, 1 do
        if self.m_dLSCodeModel._data.bookArr[i].uuid == book.uuid then
            self.m_dLSCodeModel._data.bookArr[i] = book
            break
        end
    end
end

function DLSCodeController:loadRes()
    -- 加载资源
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
end

function DLSCodeController:removeKnight(nKnightId)
	-- body

end

-- 获取单个秘典的战力
function DLSCodeController:getOneDSLPower(pageArr)
    local summary = PowerCtrl:getInstance():getSummary("WithDragon_DragonSpell")
    local power = summary:summaryOneDSL(pageArr)
    
	return power
end

    


function DLSCodeController:isViewRed()

    if not CCCommonUtilsForLua:isFunOpenByKey("DLSCode_Red_Open") then 
        return false 
    end 

    local redTime = self:getConfigRedTime()
    if redTime >  getTimeStamp()  and  self:getRedccud() == 0 then 
       return true
    end
    return false
end 

function DLSCodeController:getConfigRedTime()
    local time =   CCCommonUtilsForLua:getPropByIdGroup("data_config","dls_data","k1")
    if time and time ~= "" then 
        return  self:getTime(time)
    end
    return -1
end 
function DLSCodeController:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end


function DLSCodeController:getRedChapter()
     local num =   CCCommonUtilsForLua:getPropByIdGroup("data_config","dls_data","k3")
     
     if num and num ~= "" then 
        return tonumber(num)
     end
     return 0
end 
 function DLSCodeController:getRedccud()
    local version =   CCCommonUtilsForLua:getPropByIdGroup("data_config","dls_data","k2")

    local  tKey = PlayerInfoController:getUid().."_"..DLSCodeRedKey.."0"
    if version and version ~= "" then 
          tKey = PlayerInfoController:getUid().."_"..DLSCodeRedKey..version
    end

    return  ccud:getIntegerForKey(tKey, 0)
 end 
 function DLSCodeController:setRedccud()

    if not CCCommonUtilsForLua:isFunOpenByKey("DLSCode_Red_Open") then 
        return false 
    end 

   local version =   CCCommonUtilsForLua:getPropByIdGroup("data_config","dls_data","k2")

    local  tKey = PlayerInfoController:getUid().."_"..DLSCodeRedKey.."0"
    if version and version ~= "" then 
          tKey = PlayerInfoController:getUid().."_"..DLSCodeRedKey..version
    end
    ccud:setIntegerForKey(tKey, getTimeStamp())
    ccud:flush()
 end 

return DLSCodeController