-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 主页面node

local ForeignCiviTechNode = class("ForeignCiviTechNode", cc.TableViewCell)
local bg = {"","xinwenming_ytldsjinengkuang2.png","xinwenming_aidajinengkuang.png"}
local nameBg = {
    [0] = "ForeignCiviTechHolyLand_aidakejijingyan3",
    [1] = "ForeignCiviTech_kejijingyan3",
    [2] = "ForeignCiviTech_kejijingyan3",
    [3] = "xinwenming_aidakejijingyan3",
    [4] = "ForeignCiviTechHolyLand_aidakejijingyan3",
}
function ForeignCiviTechNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechNode.ccbi",0,nil,true,
    {'onClickOpenTree'})
    self:initView()
end

function ForeignCiviTechNode:initView()
	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("ForeignCiviTech_yongyejindu3.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(100)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.m_barNode:setRotation(-180)
    self.ui.m_barNode:addChild(bar)
    self.m_bar = bar
end

function ForeignCiviTechNode:refreshCell( info, idx )
    self.m_info = info
    self.m_idx = idx
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_parNode:removeAllChildren()
    local scienceIds = ForeignCiviTechController:getValidScienceIdsByChapterCiviType(info.civiType, info.chapterId)
    if not table.isNilOrEmpty(scienceIds) then
        local sdata = ForeignCiviTechController:getScienceDataById(scienceIds[1])
        if sdata then
            self.ui.m_chapterName:setString(getLang(sdata:getChapterName()))
            local icon = sdata:getChapterIcon()
            if not string.isNilOrEmpty(icon) then
                 
                local spr_bg = utils.getSafeSprite( bg[tonumber(info.civiType)],"blankFrame.png" )
                if spr_bg then
                    spr_bg:setPositionY(-3)
                    self.ui.m_picNode:addChild(spr_bg)
                end
            
              
                local picFrame = CCLoadSprite:call("getSF", icon .. '.png')
                if picFrame then
                    local spr = cc.Sprite:createWithSpriteFrame(picFrame)
                    self.ui.m_picNode:addChild(spr)
                end
            end
        end
        local process = ForeignCiviTechController:getChapterProcess(info.civiType, info.chapterId)
        local dotNum = math.floor(process / 0.125)
        for i =1, 7 do
            self.ui['m_proDot' .. i]:setVisible(i <= dotNum)
        end
        self.m_bar:setPercentage(process * 100)
        self.ui.m_process:setString(tostring(math.floor(process * 100 + 0.5)) .. "%")

        self.ui.m_nameBg:setSpriteFrame(CCLoadSprite:call("getSF", nameBg[tonumber(info.civiType)] .. '.png'))
        for _,id in ipairs(scienceIds) do
            local tmpData = ForeignCiviTechController:getScienceDataById(id)
            if tmpData and tmpData:isStudying() then
                local parTbl = {"NewbeePackage_0","NewbeePackage_1","NewPageGuid_0","NewPageGuid_1","NewPageGuid_2"}
                for i=1,#parTbl do
                    local par = ParticleController:call("createParticle", parTbl[i])
                    if par then
                        self.ui.m_parNode:addChild(par)
                    end
                end
                break
            end
        end
    end
end

function ForeignCiviTechNode:onClickOpenTree()
    if table.isNilOrEmpty(self.m_info) then
        return
    end
    local civiType = self.m_info.civiType
    local chapterId = self.m_info.chapterId
    local scienceIds = ForeignCiviTechController:getValidScienceIdsByChapterCiviType(civiType, chapterId)
    if table.isNilOrEmpty(scienceIds) then
        return
    end
    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechTreeView"):create(civiType, chapterId)
    PopupViewController:addPopupInView(view)
end

return ForeignCiviTechNode