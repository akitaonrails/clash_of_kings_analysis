--[[ 
    决战暗影岛:势力值
    @author: Awen
 ]]
local NA_VSView = class("NA_VSView", function() return PopupBaseView:create() end)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_VSView.create(isResult)
    local view = NA_VSView.new()
    Drequire("game.NightArena.NA_VSView_ui"):create(view, 0)
    view:initView(isResult)
    return view
end

function NA_VSView:initView(isResult)
    self.isResult = isResult
    registerTouchHandler(self)
    
    self:initResult()

    local cur = NA_Controller.aHp or 0
	local max = NA_Controller.aSumHp or 1
	local process = math.min(1, cur / max)
	process = math.max(0, process)
	self.ui.m_labelProcess1:setString(string.format("%d/%d", cur, max))
	self.ui.m_sprProcess1:setScaleX(process)

	cur = NA_Controller.bHp or 0
	max = NA_Controller.bSumHp or 1
	process = math.min(1, cur / max)
	process = math.max(0, process)
	self.ui.m_labelProcess2:setString(string.format("%d/%d", cur, max))
	self.ui.m_sprProcess2:setScaleX(process)

    self:initPlayer()
end

function NA_VSView:initResult()
    if self.isResult then
        self.ui.m_labelTitle:setVisible(false)
    
        self.ui.m_nodeResult:removeAllChildren()
        local animationName = "deffat"
        local particleName1 = "nightarena_deffat_lizi1.plist"
        local particleName2 = "nightarena_deffat_lizi2.plist"
        local scale1 = 1
        local scale2 = 1.5
    
        if NA_Controller.IsWin then
            animationName = "victory" 
            particleName1 = "nightarena_victory_lizi1.plist"
            particleName2 = "nightarena_victory_lizi2.plist"
            scale1 = 0.7
            scale2 = 1
        end
    
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local particle1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. particleName1)
        local particle2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. particleName2)
        particle1:setPosition(0, 0)
        particle1:setScale(scale1)
        particle2:setPosition(0, 0)
        particle2:setScale(scale2)
        self.ui.m_nodeResult:addChild(particle1)        
        self.ui.m_nodeResult:addChild(particle2)
    
        local jsonFile = rootPath .. "nightarena_jiesuan.json"
        local atlasFile = rootPath .. "sk_NightArenaSpine.atlas"
        if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, animationName, false)
                animationObj:setPosition(0, 0)
                self.ui.m_nodeResult:addChild(animationObj)
            end
        end
    end
end

function NA_VSView:initPlayer()
    local players = {}
    for k,v in pairs(NA_Controller.PlayerInfo or {}) do
        players[v.pointId] = v
    end

    local index = "557;717;877;1037;1197;713;873;1033;1193;869;1029;1189;1025;1185;1181;553;709;865;1021;1177;1353;1349;1345;1341;1337;405;565;725;885;1045;409;569;729;889;413;573;733;417;577;421;249;253;257;261;265;1049;893;737;581;425"
    local listIndex = string.splitNSep(index, ";")
    for i,v in ipairs(listIndex or {}) do
        local spr = self.ui["m_spr" .. v]
        if spr then
            local name
            if players[v] then
                if atoi(players[v].curHp) <= 0 then
                    name = "nightarena_14.png"
                else
                    if players[v].campAB == "1" then
                        name = "nightarena_11.png"
                    else
                        name = "nightarena_10.png"
                    end
                end
            else
                name = "nightarena_12.png"
            end
            local frame = CCLoadSprite:call("getSF", name)
            if frame then
                spr:setSpriteFrame(frame)
            end
        end
    end
end

function NA_VSView:onEnter ()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function NA_VSView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

function NA_VSView:onClickBtnClose()
    self:closeSelf()
    if self.isResult then
        NA_Controller:openRankView(true)
    end
end

-------------------------------------------------------------- 
function NA_VSView:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        return true
    end
    return false
end

function NA_VSView:onTouchMoved(x, y)
end

function NA_VSView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        self:onClickBtnClose()
    end
end

return NA_VSView