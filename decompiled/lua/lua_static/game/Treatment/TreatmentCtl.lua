local TreatmentCtl = class("TreatmentCtl")
local _instance = _instance or nil

TREATMENT_TYPE = {
    FactionKindom				= 1,-- 纷争
    FightForThrone 				= 2,-- 王国
}
function TreatmentCtl.getInstance()
    if not _instance then
        _instance = TreatmentCtl.new()
    end
    return _instance
end

function TreatmentCtl:ctor()
	self.potionNum = 0
end

function TreatmentCtl:getPotionNum()
	return self.potionNum
end

function TreatmentCtl:setPotionNum(potionNum)
	self.potionNum = atoi(potionNum)
end

function TreatmentCtl:getCostItemPic(treatmentType)
	local icon = "treatment_icon_yaoji.png"
	if treatmentType == TREATMENT_TYPE.FightForThrone then
		icon = "treatment_icon_yaojiwz.png"
	end
	return icon
end

function TreatmentCtl:purge()
end

----------------------------- cmd start -----------------------------
function TreatmentCtl:reqTreatmentInfo(treatmentType,callBack)
	local cmdname = ""
	if treatmentType == TREATMENT_TYPE.FactionKindom then
		cmdname = "clashCivilizationPotion.info"
	elseif treatmentType == TREATMENT_TYPE.FightForThrone then
		cmdname = "throneFight2026.info"
	end
	if string.isNilOrEmpty(cmdname) then
		return
	end
    utils.requestServer(cmdname, nil, nil, function ( tbl,dict )
        if callBack then
            callBack(tbl)
        end
		CCSafeNotificationCenter:call("postNotification", "TreatmentView_update", dict)
	end)
end
----------------------------- cmd end -----------------------------

----------------------------- func start -----------------------------
function TreatmentCtl:addAndUpdOwnNode(data)
    local baseNode = data.baseNode
	if not baseNode then return end

	local iconName = data.icon
	local iconMaxSize = data.iconMaxSize or 60
	local iconSpr = baseNode:getChildByTag(2)
	if not iconSpr then
		iconSpr = CCLoadSprite:call("createSprite",iconName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, iconMaxSize, true)
		iconSpr:setAnchorPoint(cc.p(0, 0.5))
		iconSpr:setTag(2)
		baseNode:addChild(iconSpr)
	end
	
	local descFontSize = data.descFontSize or 24
    local str = data.desc .. data.count
    local tempLabel = cc.Label:createWithSystemFont(str, "Helvetica", descFontSize, cc.size(0.0,0))
    local lbWidth = tempLabel and tempLabel:getContentSize().width or 0
	baseNode:removeChildByTag(3)
	local descLabel = baseNode:getChildByTag(3)
	if not descLabel then
        local hyperText = "<s "..descFontSize.."><c bcbcbcff>" .. data.desc .."<c c9bd99ff>".. data.count
	    descLabel = IFHyperlinkText:call("create", hyperText, cc.size(lbWidth+10,0), true)
        descLabel:setAnchorPoint(cc.p(1, 0.5))
        descLabel:setTag(3)
        baseNode:addChild(descLabel)
	end
	local iconSizeW = iconMaxSize
    local totalWidth = iconSizeW + 10 + lbWidth
    descLabel:setPosition(totalWidth*0.5,0)
    iconSpr:setPosition(-totalWidth*0.5,0)
	return baseNode
end

return TreatmentCtl