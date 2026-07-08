

local FactionKingdomTechRecommentCell = class("FactionKingdomTechRecommentCell", function()
    return cc.Layer:create()
end)


function FactionKingdomTechRecommentCell:create()
	local view = FactionKingdomTechRecommentCell.new()
	Drequire("game.NewWorld.tech.FactionKingdomTechRecommentCell_ui"):create(view, 0)
    view:initView()
	return view
end

function FactionKingdomTechRecommentCell:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    self.ctl = require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
end

function FactionKingdomTechRecommentCell:refreshCell(info, idx)
    self.data = info
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", info.icon..".png"))
    self.ui.m_lv:setString( info.scienceLv .."/".. self.ctl:getMaxLevelById(info.scienceId) )
    -- self.ui.m_title:setString( getLang( info.name) .. " LV." ..info.scienceLv )
    local titleStr = "<s 16><c a7a7a7ff>"..getLang( info.name) .. "<s 18><c F5C874ff> LV." ..info.scienceLv 
    self.m_title = IFHyperlinkText:call("create", titleStr, cc.size(400,0), false, false)
    self.m_title:setAnchorPoint(0,0)
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_titleNode:addChild(self.m_title)

    if info.effectIds == nil or info.effectValues == nil then 
        -- self.ui.m_des:setString( "" )
        self.ui.m_desNode:removeAllChildren()
    else
        local effectIds = string.split(info.effectIds, ";")
        local effectValues = string.split(info.effectValues, ";")
    
        local subStr = tonumber(effectValues[1])
        local strFormat = subStr == math.floor(subStr) and '%0d' or nil
        -- self.ui.m_des:setString( getLang(info.description) .. DataController.LuaEffectController:getEffectFormatStr(effectIds[1], effectValues[1], strFormat) )    
        local desStr = "<s 16><c a7a7a7ff>"..getLang(info.description) .. "<s 18><c F5C874ff>" ..DataController.LuaEffectController:getEffectFormatStr(effectIds[1], effectValues[1], strFormat)
        self.m_des = IFHyperlinkText:call("create", desStr, cc.size(400,0), false, false)
        self.ui.m_desNode:removeAllChildren()
        self.m_des:setAnchorPoint(0,0)
        self.ui.m_desNode:addChild(self.m_des)
    end
    --  self.ui.m_score:setString( getLang("52248160") .. info.kingdomScore )
    local scoreStr = "<s 16><c a7a7a7ff>"..getLang("52248160") .. "<s 18><c F5C874ff>" .. info.kingdomScore
    self.m_score = IFHyperlinkText:call("create", scoreStr, cc.size(400,0), false, false)
    self.m_score:setAnchorPoint(0,0)
    self.ui.m_scoreNode:removeAllChildren()
    self.ui.m_scoreNode:addChild(self.m_score)

    --self.ui.m_recCheck:setSelect( d.isRecommend == "1" )
    self.ui.m_selectTag:setVisible( info.isRecommend == 1 )
end

function FactionKingdomTechRecommentCell:onSelectChange()
    self.ui.m_selectTag:setVisible( not self.ui.m_selectTag:isVisible())
    if self.ui.m_selectTag:isVisible() then 
        if self.data.selectOwner.selectedNum <1 then 
            self.ui.m_selectTag:setVisible( not self.ui.m_selectTag:isVisible())
            LuaController:flyHint( "", "",getLang("52248165"))--52248165=推荐已经到达上限
            return 
        end
        self.data.isRecommend = 1
    else
        self.data.isRecommend = 0
    end
    CCSafeNotificationCenter:postNotification("FactionKingdomTech_Recomment_Change")
end

return FactionKingdomTechRecommentCell