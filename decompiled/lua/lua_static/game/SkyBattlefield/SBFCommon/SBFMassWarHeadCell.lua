
local SBFMassWarHeadCell = class("SBFMassWarHeadCell",
function()
    return cc.Layer:create()
end
)
SBFMassWarHeadCell.__index = SBFMassWarHeadCell

function SBFMassWarHeadCell:create(icon, uid, picVer, picfraId)
    local view = SBFMassWarHeadCell.new()
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_MONSTERLAYERBUST)
	utils.getExtendClass( "Template_ui" ):create(view,"SBFMassWarHeadCell.ccbi",1,nil,true,{} )
    view:initView(icon, uid, picVer, picfraId)
    return view
end

function SBFMassWarHeadCell:initView(m_icon, m_uid, m_picVer, m_picfraId)
    dump("SBFMassWarHeadCell:initView m_icon:"..m_icon.." m_uid:"..m_uid)
    if m_icon ~= "ICON_jiahao" then
        local picSpr =  CCCommonUtilsForLua:call("makeUserHeadIcon", m_uid, m_icon, m_picfraId, m_picVer, 70)
        self.ui.m_iconNode:addChild(picSpr)
    else
        m_icon = "ICON_jiahao.png";
        local iconSpr = CCLoadSprite:createSprite(m_icon)
        self.ui.m_iconNode:addChild(iconSpr)
    end
end

function SBFMassWarHeadCell:onEnter()
    
end

function SBFMassWarHeadCell:onExit()

end

return SBFMassWarHeadCell

