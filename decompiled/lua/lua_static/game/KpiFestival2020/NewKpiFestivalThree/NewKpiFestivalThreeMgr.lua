-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 

local superClass = require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr")
local NewKpiFestivalThreeMgr = class("NewKpiFestivalThreeMgr",superClass)

local SwitchIndex = utils.toNumberEnum({
    {"Libao",1},
    {"Nafu"},
    {"Shop"},
})

local _instance = nil
function NewKpiFestivalThreeMgr.getInstance()
    if _instance == nil then
        _instance = NewKpiFestivalThreeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewKpiFestivalThreeMgr:showMainView(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self:getDynRes()) then
            local view = Drequire("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function NewKpiFestivalThreeMgr:getBasinMgrIns(  )
    self.m_basinMgr = self.m_basinMgr or require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeBasinMgr").getInstance()
    return self.m_basinMgr
end

function NewKpiFestivalThreeMgr:getShopMgrIns(  )
    self.m_shopMgrIns = self.m_shopMgrIns or require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeShopMgr").getInstance()
    return self.m_shopMgrIns
end

function NewKpiFestivalThreeMgr:getLogoPng(  )
    return "NewKpiFestivalThree_02.png"
end

function NewKpiFestivalThreeMgr:getActId(  )
	return "57629"
end

function NewKpiFestivalThreeMgr:isIconOpen(  )
    return self:_isIconOpen() and not self:tiemNotOpen()
end

function NewKpiFestivalThreeMgr:_isIconOpen(  )
    return self:_isOpen("m_openFlag_gamble","discount_gamble_new") and 
     self:_isOpen("m_openFlag_mall","discount_mall_new")
end

function NewKpiFestivalThreeMgr:getDynRes(  )
    return "NewKpiFestivalThree_face"
end

function NewKpiFestivalThreeMgr:getLibaoShowType(  )
    return "326"
end

function NewKpiFestivalThreeMgr:getLocalDataGroupName(  )
    return "festival_title_new"
end

return NewKpiFestivalThreeMgr