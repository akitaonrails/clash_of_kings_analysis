local SacrificeMgr = class("SacrificeMgr")

local _instance = nil
function SacrificeMgr.getInstance()
    if _instance == nil then
        _instance = SacrificeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SacrificeMgr:ctor()
    self.m_viewEvent = utils.getEventClass():create()
end

function SacrificeMgr:purge()

end

function SacrificeMgr:getViewEvent()
    return self.m_viewEvent
end

return SacrificeMgr