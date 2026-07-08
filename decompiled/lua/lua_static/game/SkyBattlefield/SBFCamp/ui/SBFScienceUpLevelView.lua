
local SBFScienceUpLevel = class("SBFScienceUpLevel", PopupBaseView)

local SBFScienceUpLevelCell = class("SBFScienceUpLevelCell", function()
    return cc.Layer:create()
end)

local SBFNewBuildCell = class("SBFNewBuildCell", function()
    return cc.Layer:create()
end)
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SBFScienceUpLevelCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFScienceUpLevelCell.ccbi",0,nil,true,{
        'onUpLevelClick',
    })
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
   -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_upLevelBtn, "升级")
end


function SBFScienceUpLevelCell:refreshCell(info,idx)
    self.m_type = type
    self:refreshCellType1(info , idx)
end


function SBFScienceUpLevelCell:refreshCellType1(info , idx)
    self.m_info = info
    local localData = SBFCampCtrl.getInstance():getScienceById(info.id)
    if localData then
        local name = "据点"..info.level --locaklData.name..info.level
        self.ui.m_level:setString(name)
        self.ui.m_des:setString(getLang(localData.des))
    end
    self.ui.m_progressLab:setString(info.level.."/"..info.configMaxLevel)
    self.ui.m_btnLab:setString("x"..info.consume)
    self.ui.m_name:setString(getLang(localData.name))
    self.ui.m_level:setString("LV."..info.level)
    local next_level = tonumber(info.level)  >= tonumber(info.configMaxLevel) and info.configMaxLevel or info.level + 1
    self.ui.m_nextLevel:setString("LV."..next_level)
    self.ui.m_curValue:setString("+"..info.currentConfigAdd)
    self.ui.m_addValue:setString("+"..info.next)
    self.ui.m_progress:setScaleX(tonumber(info.level/tonumber(info.configMaxLevel)))
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", localData.icon..".png"))
    self.ui.m_icon:setScale(0.3)
    self.ui.m_upLevelBtn:setVisible(true)
    self.ui.m_maxLab:setVisible(false)
    if tonumber(info.level)  >= tonumber(info.configMaxLevel) then
        self.ui.m_upLevelBtn:setVisible(false)
        self.ui.m_maxLab:setVisible(true)
        self.ui.m_nextLevel:setVisible(false)
        self.ui.m_addValue:setVisible(false)
        self.ui.m_btnLab:setVisible(false)
        self.ui.m_currIcon:setVisible(false)
        self.ui.m_maxLab:setString("Max")
        self.ui.m_arrow:setVisible(false)
       -- self.ui.m_btnLab:setString("max")
    end
end
-- 升级
function SBFScienceUpLevelCell:onUpLevelClick()
        -- body
    if tonumber(self.m_info.consume) > tonumber(SBFCampCtrl.getInstance().m_currencyNum) then
        LuaController:flyHint("", "", getLang("52661197"))
        return
    end
    local function callfunc()
        SBFCampCtrl.getInstance():reqScienceUpLevel(self.m_info.id)
    end  
    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    local view = YesNoDialog3.create("", getLang("52661399"), callfunc, {oneBtnOK = false})      	
    PopupViewController:addPopupView(view)
end



function SBFNewBuildCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFNewBuildCell.ccbi",0,nil,true,{
        'onUpLevelClick',"onReActivity",
    })
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
   -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_upLevelBtn, "升级")
end


function SBFNewBuildCell:refreshCell(info , idx,type)
   
   
        self:refreshCellType2(info , idx)
  
end

function SBFNewBuildCell:refreshCellType2(info , idx)
    self.m_info = info
    
    self.ui.m_upLevelBtn:setVisible(true)
    self.ui.m_maxLab:setVisible(true)
   
    self.ui.m_pNodeProRoot:setVisible(self.m_info.active == 1)
    self.ui.m_name:setString(self.m_info.name)
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_info.pic..".png"))
    self.ui.m_icon:setScale(0.25)
    self.ui.m_maxLab:setString(getLang("681504"))
    self.ui.m_pLabelDes:setString(self.m_info.dse)
    local temp = "( X".. info.point.x .. ", Y".. info.point.y..")"
    -- local temp = string.join("", tostring(info.point.x), ",", tostring(info.point.y))
    self.ui.m_pLabelPos:setString(temp)
    if self.m_info.active == 1 then
        self.ui.m_progressLab:setString(info.cityDef.."/"..info.cityDefMax)
        self.ui.m_progress:setScaleX(tonumber(info.cityDef/tonumber(info.cityDefMax)))
    end
    
    local isViewButton = self.m_info.active == 1 and self.m_info.activeTimes == 1 and self.m_info.select == 1
    self.ui.m_pReActivity:setVisible(isViewButton)
end
function SBFNewBuildCell:onReActivity()
    local info = self.m_info
    if not info then
        return
    end
    -- select=2 的建筑不可二次激活（与列表里 config.select 过滤一致，此处直接忽略）
    if tonumber(info.select) == 2 then
        return
    end
    if info.active ~= 1 or tonumber(info.activeTimes) ~= 1 or tonumber(info.select) ~= 1 then
        return
    end
    local pointId = info.pointId
    if not pointId or pointId == 0 then
        return
    end
    local luaMap = {
        index = pointId,
        sky_build_id = tostring(info.id),
        isReActive = true,
    }
    local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildListView"):create(luaMap)
    if view then
        PopupViewController:addPopupInView(view)
    end
end
-- 升级
function SBFNewBuildCell:onUpLevelClick()


        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            WorldMapView:call("gotoTilePoint", self.m_info.point)
        end
        PopupViewController:call("removeAllPopupView")
   
   
end

function SBFScienceUpLevel:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
     CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFScienceUpLevel.ccbi",0,nil,true,{
        'onClickClose','onReturnButtonClick','onTaskClick','onSearchClick','onRankClick','onHelpClick', 'onTypeBtn1Click', 'onTypeBtn2Click',
    })
	self:initView()
end
-- initView -- 初始化视图
function SBFScienceUpLevel:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
    self.showType = 1
    self:initTableView()
 --   self:showView()
   
    self:refreshView()
    self:onTypeBtn1Click()
    self.ui.m_pLabelRank2:setString(getLang("360461"))
    self.ui.m_pLabelRank1:setString(getLang("360460"))
    return true
end
-- 刷新升级数据
function SBFScienceUpLevel:refreshData(tbl)

    local arr =  skyController:getNewBuildPos(skyController.myDirection)
    
    local  getActiveBuild = function(id)
        for  k,v in pairs(tbl.buildArr) do 
            if v.active == "1" and  v.buildId == id then  --已经激活 
                return v
            end
        end
        return nil
    end

    self.newBuildArrs = {}
    for  _,build in pairs(arr) do 
         
          local data =  getActiveBuild(build.id)
           
          if data then 
             
            local tmpData =  skyController:getSkySelecttableBuildData(data.optionId)
             self.newBuildArrs[#self.newBuildArrs + 1] = {
                 id = build.id,
                 pointId = tonumber(data.pointId),
                 cityDef = data.cityDef,
                 cityDefMax = data.cityDefMax,
                 active = 1,
                 pic =  tmpData.pic,
                 point =  WorldController:call("getPointByIndex", tonumber(data.pointId)),
                 name = getLang(tmpData.name),
                 dse = getLang(tmpData.des),
                 activeTimes =  tonumber(data.activeTimes),
                 select =  tonumber(tmpData.select),
                 pointType = tonumber(build.pointType)
             }
          else 

            local  tmpSelect = 1
            local tpName = getLang("360426")
            local tpDse = getLang("360425")


            if tonumber(build.pointType) == WorldCityType.SKY_MECHANICAL_CAMP then 
                tpName = getLang("360472")
                tpDse = getLang("360474")
                tmpSelect = 2
            elseif tonumber(build.pointType) == WorldCityType.SKY_ASSEMBLY_HALL then 
                tpName = getLang("360473")
                tpDse = getLang("360475")
                 tmpSelect = 2
            end
            self.newBuildArrs[#self.newBuildArrs + 1] = {
                 active = 0,
                 point = ccp(build.x, build.y),
                 pic = "new_build_ruins",
                 name = tpName,
                 dse = tpDse,
                 activeTimes = -1,
                 select =  tonumber(tmpSelect),
                 id = build.id,
                 pointType = tonumber(build.pointType),
             }
          end  
    end 

    -- active、select 相同时：SKY_MECHANICAL_CAMP → SKY_ASSEMBLY_HALL → SKY_BUILDING_LOCATION，其余类型靠后
    local function newBuildPointTypeOrder(pt)
        pt = tonumber(pt)
        if pt == WorldCityType.SKY_MECHANICAL_CAMP then
            return 1
        elseif pt == WorldCityType.SKY_ASSEMBLY_HALL then
            return 2
        elseif pt == WorldCityType.SKY_BUILDING_LOCATION then
            return 3
        end
        return 4
    end

    table.sort(self.newBuildArrs, function(a, b)
        if a.active ~= b.active then
            return a.active > b.active
        end
        local sa = a.select or 0
        local sb = b.select or 0
        if sa ~= sb then
            return sa > sb
        end
        return newBuildPointTypeOrder(a.pointType) < newBuildPointTypeOrder(b.pointType)
    end)
end
function SBFScienceUpLevel:onEnter()
    self.ui.m_titleTxt:setString(getLang("102171"))
    UIComponent:call("showPopupView", 5)
	registerScriptObserver(self, self.appointmentSuccess, "APPOINTMENT_SUCCESS")
    registerScriptObserver(self, self.refreshView, "SCIENCE_REFRESH")
    gNotifierCenter:listen("sky_war_optionBuildData", self.refreshData, self) 
    skyController:requestOptionBuildData()
end

function SBFScienceUpLevel:onExit()
	unregisterScriptObserver(self, "APPOINTMENT_SUCCESS")
    unregisterScriptObserver(self, "LEADER_SEARCH_CALLBACK")
    gNotifierCenter:ignore("sky_war_optionBuildData", self.refreshData, self)
    --gNotifierCenter:ignoreScope(self)
end

function SBFScienceUpLevel:showView()
   if skyController:isbattlefieldLeader() then
        self.ui.m_buttonNode:setVisible(true)
   else 
        self.ui.m_buttonNode:setVisible(false)
        local  posY = self.ui.m_listNode:getPositionY()
        self.ui.m_listNode:setPositionY(posY + 62)
   end
end

function SBFScienceUpLevel:onTypeBtn1Click()
 

    self.ui.m_pTypeBtn1:setEnabled(false)
    self.ui.m_pTypeBtn2:setEnabled(true)
    
	self.ui.m_pLabelRank1:setColor(cc.c3b(251, 235, 187))
	self.ui.m_pLabelRank2:setColor(cc.c3b(166, 171, 176))
     
    self.showType = 1
    self:refreshView()
end

function SBFScienceUpLevel:onTypeBtn2Click()
   

    self.ui.m_pTypeBtn1:setEnabled(true)
    self.ui.m_pTypeBtn2:setEnabled(false)

	self.ui.m_pLabelRank2:setColor(cc.c3b(251, 235, 187))
	self.ui.m_pLabelRank1:setColor(cc.c3b(166, 171, 176))
    
    self.showType = 2
    self:refreshView()
    
end

-- 刷新升级数据
function SBFScienceUpLevel:upDataAppointment()
    self.ui.m_numVote:setString(self.m_campCtrl.curHaveVote)
    for key, v in pairs(self.m_cellTbl) do
       
    end
end

function SBFScienceUpLevel:refreshView()
    
    if self.showType == 1 then 
            table.sort(self.m_campCtrl.m_scienceInfo,function(a,b)
            return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
        end)
        self.m_tableView:reloadData()
        --self.ui.m_numVote:setString(self.m_campCtrl.curHaveVote)
      
        self.ui.m_tips:setString(getLang("52661198")..self.m_campCtrl.m_currencyNum)
        self.ui.m_cityValueIcon:setPosition(self.ui.m_tips:getPositionX() - self.ui.m_tips:getContentSize().width/2,self.ui.m_tips:getPositionY())
    else 

    end 
    local  str = (self.showType == 1)  and "52661199" or "360463"
    self.ui.m_haveLabel:setString(getLang(str))
    self.m_tableView:reloadData()
end

function SBFScienceUpLevel:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    
    self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getPositionY()))
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_cellTbl = {}
end

function SBFScienceUpLevel:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self:getListData() then return end
     
    local  cell = self.showType == 1 and   SBFScienceUpLevelCell:create(self.ui.m_listNode)  or SBFNewBuildCell:create(self.ui.m_listNode)
    if cell then
        cell:refreshCell(self:getListData()[luaIdx],luaIdx)
        self.m_cellTbl[idx] = cell
    end
	return cell
end

function SBFScienceUpLevel:numberOfCellsInTableView()
    return math.ceil(#self:getListData() )
end

function SBFScienceUpLevel:numberOfGridsInCell()
    return 1
end

function SBFScienceUpLevel:gridSizeForTable()
    return 640, 250
end

function SBFScienceUpLevel:getListData()
    if self.showType == 1 then
        return self.m_campCtrl.m_scienceInfo
    else
        return self.newBuildArrs or {}
    end
end 
function SBFScienceUpLevel:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFScienceUpLevel:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661407"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end
return SBFScienceUpLevel
