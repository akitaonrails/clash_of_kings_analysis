local RacingSkillViewCell = class("RacingSkillViewCell", cc.TableViewCell)
local TournamentControllerInst = TournamentControllerInst
function RacingSkillViewCell:ctor()
end
   

function RacingSkillViewCell:create()
    local view = RacingSkillViewCell.new()
    Drequire("game.tournament.RacingSkillViewCell_ui"):create(view, 0)
    if view:initView() then return view end
end
function RacingSkillViewCell:onEnter()

end

function RacingSkillViewCell:onExit()
  
end

function RacingSkillViewCell:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    return true
end

function RacingSkillViewCell:refreshCell( info,idx,tab )
    TournamentControllerInst = tab._ctr
	local skill_id,skill_grop = unpack(info)

	local skill_info = TournamentControllerInst:getLadderWrSkillById(skill_id)

	local skill_lvl = skill_info.level
	-- dump(skill_info,"skill_info....")
	local iconPath = skill_info.icon
	-- cclog("iconPath is %s",iconPath)
	local icon = utils.getSafeSprite(iconPath,"btn_help02.png")
	-- CCLoadSprite:createSprite(iconPath)
    self.ui.m_skillImage:addChild(icon)
    local img_size = self.ui.m_skillImage:getContentSize()
    icon:setPosition(cc.p(img_size.width/2, img_size.height/2))


    self.ui.m_text1:setString("Lv." .. skill_lvl)
    self.ui.m_text2:setString(getLang(skill_info.name))

    local descStr = skill_info.desc
    local value = skill_info.value or ""
    local showDesc = ""

    if nil == value and nil ~= descStr then
        showDesc = getLang(descStr)
    else
        showDesc = getLang(descStr,unpack(string.split(value, "|")))
        -- self:setCellDesc(descStr, string.split(value, "|"))
    end

    self.ui.m_text3:setString(showDesc)
end


return RacingSkillViewCell