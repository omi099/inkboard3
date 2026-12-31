#!/usr/bin/env bash
set -euo pipefail

NO_BUILD=false
if [[ "${1:-}" == "--no-build" ]]; then
  NO_BUILD=true
fi

echo "==> Anydraw Ultimate Apex Omni v210 (Wacom Audit + Live Laser Glow + Live Smooth)..."
command -v dotnet >/dev/null 2>&1 || { echo "ERROR: .NET SDK 8 not found."; exit 1; }

rm -rf TeachingAnnotator
dotnet new wpf -n TeachingAnnotator -f net8.0 --force
cd TeachingAnnotator
rm -f App.xaml App.xaml.cs MainWindow.xaml MainWindow.xaml.cs 2>/dev/null || true

cat > TeachingAnnotator.csproj << 'ANYDRAW_EOF'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net8.0-windows10.0.19041.0</TargetFramework>
    <UseWPF>true</UseWPF>
    <Nullable>disable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <LangVersion>latest</LangVersion>
    <AssemblyName>Anydraw</AssemblyName>
    <RootNamespace>TeachingAnnotator</RootNamespace>
    <ApplicationTitle>Anydraw Ultimate Omni</ApplicationTitle>
    <Version>210.0.0</Version>
    <ApplicationHighDpiMode>PerMonitorV2</ApplicationHighDpiMode>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="PdfSharp" Version="6.1.1" />
    <PackageReference Include="System.Text.Encoding.CodePages" Version="8.0.0" />
  </ItemGroup>
</Project>
ANYDRAW_EOF

cat > App.xaml << 'ANYDRAW_EOF'
<Application x:Class="TeachingAnnotator.App"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
             StartupUri="MainWindow.xaml">
    <Application.Resources/>
</Application>
ANYDRAW_EOF

cat > App.xaml.cs << 'ANYDRAW_EOF'
using System;
using System.Windows;

namespace TeachingAnnotator
{
    public partial class App : Application
    {
        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
            DispatcherUnhandledException += (s, args) =>
            {
                MessageBox.Show($"Unexpected UI Error:\n{args.Exception.Message}", "Anydraw Recovery", MessageBoxButton.OK, MessageBoxImage.Error);
                args.Handled = true;
            };
            AppDomain.CurrentDomain.UnhandledException += (s, args) =>
            {
                MessageBox.Show($"Fatal Error:\n{args.ExceptionObject}", "Anydraw Crash", MessageBoxButton.OK, MessageBoxImage.Error);
            };
        }
    }
}
ANYDRAW_EOF

cat > MainWindow.xaml << 'ANYDRAW_EOF'
<Window x:Class="TeachingAnnotator.MainWindow"
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    xmlns:local="clr-namespace:TeachingAnnotator"
    Title="Anydraw Ultimate Omni" WindowState="Maximized" WindowStartupLocation="CenterScreen"
    UseLayoutRounding="True" SnapsToDevicePixels="True"
    PreviewKeyDown="Window_PreviewKeyDown" KeyUp="Window_KeyUp" Closing="Window_Closing" DpiChanged="Window_DpiChanged"
    SourceInitialized="Window_SourceInitialized"
    StylusInRange="Window_StylusInRange" StylusOutOfRange="Window_StylusOutOfRange"
    PreviewStylusInAirMove="Window_PreviewStylusInAirMove" PreviewStylusMove="Window_PreviewStylusMove"
    PreviewStylusButtonDown="Window_PreviewStylusButtonDown" PreviewStylusButtonUp="Window_PreviewStylusButtonUp"
    StateChanged="Window_StateChanged" FontFamily="Segoe UI Variable, Segoe UI, Helvetica, Arial, sans-serif"
    Background="{DynamicResource ThemeWindowBg}">

<WindowChrome.WindowChrome><WindowChrome CaptionHeight="0" GlassFrameThickness="0" ResizeBorderThickness="6"/></WindowChrome.WindowChrome>

<Window.Resources>
    <SolidColorBrush x:Key="ThemeWindowBg" Color="#09090D"/>
    <SolidColorBrush x:Key="ThemeChromeBg" Color="#CC111217"/>
    <LinearGradientBrush x:Key="ThemeIslandBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#E01C1E26" Offset="0"/><GradientStop Color="#C4101116" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="ThemeDockBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#D81B1D25" Offset="0"/><GradientStop Color="#BE101116" Offset="1"/></LinearGradientBrush>
    <SolidColorBrush x:Key="ThemePopoverBg" Color="#EC14151B"/>
    <LinearGradientBrush x:Key="ThemeRimBrush" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#78FFFFFF" Offset="0"/><GradientStop Color="#28FFFFFF" Offset="0.5"/><GradientStop Color="#14FFFFFF" Offset="1"/></LinearGradientBrush>
    <SolidColorBrush x:Key="ThemeTextPrimary" Color="#F8FAFC"/>
    <SolidColorBrush x:Key="ThemeTextMuted" Color="#94A3B8"/>
    <SolidColorBrush x:Key="ThemeAccentBrush" Color="#0A84FF"/>
    <SolidColorBrush x:Key="ThemeActiveToolBg" Color="#330A84FF"/>
    <SolidColorBrush x:Key="ThemeActiveToolBorder" Color="#880A84FF"/>
    <SolidColorBrush x:Key="ThemeHoverBg" Color="#26FFFFFF"/>
    <SolidColorBrush x:Key="ThemeInputBg" Color="#0B0C10"/>
    <SolidColorBrush x:Key="ThemeDividerBrush" Color="#22FFFFFF"/>

    <Style TargetType="ToolTip">
        <Setter Property="Background" Value="{DynamicResource ThemePopoverBg}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/>
        <Setter Property="BorderBrush" Value="{DynamicResource ThemeRimBrush}"/><Setter Property="BorderThickness" Value="1"/>
        <Setter Property="Padding" Value="10,6"/><Setter Property="Placement" Value="Bottom"/><Setter Property="VerticalOffset" Value="6"/>
        <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ToolTip"><Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter TextElement.FontSize="12" TextElement.FontWeight="Medium"/></Border></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="CheckBox">
        <Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/><Setter Property="FontSize" Value="12.5"/><Setter Property="Cursor" Value="Hand"/>
        <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Background="Transparent">
                <Border x:Name="box" Width="16" Height="16" CornerRadius="5" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeTextMuted}" BorderThickness="1.2" Margin="0,0,9,0" VerticalAlignment="Center">
                    <Path x:Name="check" Data="M 3 8 L 6.5 11.5 L 13 4.5" Stroke="White" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Visibility="Collapsed"/>
                </Border><ContentPresenter VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="box" Property="BorderBrush" Value="{DynamicResource ThemeAccentBrush}"/></Trigger>
                <Trigger Property="IsChecked" Value="True"><Setter TargetName="box" Property="Background" Value="{DynamicResource ThemeAccentBrush}"/><Setter TargetName="box" Property="BorderBrush" Value="{DynamicResource ThemeAccentBrush}"/><Setter TargetName="check" Property="Visibility" Value="Visible"/></Trigger>
            </ControlTemplate.Triggers>
        </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="OverlayRadio" TargetType="RadioButton">
        <Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/><Setter Property="FontSize" Value="13.5"/><Setter Property="Cursor" Value="Hand"/>
        <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Background="Transparent">
                <Border x:Name="ring" Width="16" Height="16" CornerRadius="8" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeTextMuted}" BorderThickness="1.4" Margin="0,0,10,0" VerticalAlignment="Center">
                    <Ellipse x:Name="dot" Width="8" Height="8" Fill="{DynamicResource ThemeAccentBrush}" Visibility="Collapsed"/>
                </Border><ContentPresenter VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ring" Property="BorderBrush" Value="{DynamicResource ThemeAccentBrush}"/></Trigger>
                <Trigger Property="IsChecked" Value="True"><Setter TargetName="ring" Property="BorderBrush" Value="{DynamicResource ThemeAccentBrush}"/><Setter TargetName="dot" Property="Visibility" Value="Visible"/></Trigger>
            </ControlTemplate.Triggers>
        </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="Slider">
        <Setter Property="Cursor" Value="Hand"/><Setter Property="VerticalAlignment" Value="Center"/>
        <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Slider">
            <Grid Height="22" Background="Transparent">
                <Border Height="4" CornerRadius="2" Background="{DynamicResource ThemeDividerBrush}" VerticalAlignment="Center"/>
                <Track x:Name="PART_Track">
                    <Track.DecreaseRepeatButton><RepeatButton Command="{x:Static Slider.DecreaseLarge}" Focusable="False"><RepeatButton.Template><ControlTemplate TargetType="RepeatButton"><Border Height="4" CornerRadius="2" Background="{DynamicResource ThemeAccentBrush}" VerticalAlignment="Center"/></ControlTemplate></RepeatButton.Template></RepeatButton></Track.DecreaseRepeatButton>
                    <Track.IncreaseRepeatButton><RepeatButton Command="{x:Static Slider.IncreaseLarge}" Focusable="False"><RepeatButton.Template><ControlTemplate TargetType="RepeatButton"><Border Height="4" Background="Transparent"/></ControlTemplate></RepeatButton.Template></RepeatButton></Track.IncreaseRepeatButton>
                    <Track.Thumb><Thumb><Thumb.Template><ControlTemplate TargetType="Thumb"><Ellipse x:Name="knob" Width="12" Height="12" Fill="#FFFFFF" Stroke="{DynamicResource ThemeAccentBrush}" StrokeThickness="1.8"/><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="knob" Property="Fill" Value="{DynamicResource ThemeAccentBrush}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Thumb.Template></Thumb></Track.Thumb>
                </Track>
            </Grid>
        </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="ContextMenu"><Setter Property="Background" Value="{DynamicResource ThemePopoverBg}"/><Setter Property="BorderBrush" Value="{DynamicResource ThemeRimBrush}"/><Setter Property="BorderThickness" Value="1"/><Setter Property="Padding" Value="6"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ContextMenu"><Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12" Padding="{TemplateBinding Padding}"><ItemsPresenter/></Border></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="MenuItem"><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/><Setter Property="FontSize" Value="12.5"/><Setter Property="FontWeight" Value="Medium"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="MenuItem"><Border x:Name="itemBg" Background="Transparent" CornerRadius="7" Padding="12,7" Margin="0,1"><ContentPresenter ContentSource="Header" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsHighlighted" Value="True"><Setter TargetName="itemBg" Property="Background" Value="{DynamicResource ThemeHoverBg}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="{x:Static MenuItem.SeparatorStyleKey}" TargetType="Separator"><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Separator"><Rectangle Height="1" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,4"/></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="Button" x:Key="DropdownItem"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Padding" Value="12,7"/><Setter Property="Margin" Value="0,1"/><Setter Property="HorizontalContentAlignment" Value="Left"/><Setter Property="FontSize" Value="12.5"/><Setter Property="FontWeight" Value="Medium"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="{DynamicResource ThemeHoverBg}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="Button" x:Key="SegmentChip"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextMuted}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Padding" Value="9,5"/><Setter Property="Margin" Value="2"/><Setter Property="FontSize" Value="11"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="{DynamicResource ThemeHoverBg}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="Button" x:Key="IconButton"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextMuted}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="{DynamicResource ThemeHoverBg}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.32"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="Button" x:Key="CaptionButton"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextMuted}"/><Setter Property="Width" Value="44"/><Setter Property="Height" Value="30"/><Setter Property="WindowChrome.IsHitTestVisibleInChrome" Value="True"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border></ControlTemplate></Setter.Value></Setter><Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="{DynamicResource ThemeHoverBg}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/></Trigger></Style.Triggers></Style>
    <Style TargetType="Button" x:Key="CloseCaptionButton" BasedOn="{StaticResource CaptionButton}"><Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#E81123"/><Setter Property="Foreground" Value="White"/></Trigger></Style.Triggers></Style>
    <Style TargetType="RadioButton" x:Key="GlassTool"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextMuted}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Margin" Value="1,0"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton"><Border x:Name="border" Background="{TemplateBinding Background}" BorderBrush="Transparent" BorderThickness="1" CornerRadius="9" Padding="8,6"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="border" Property="Background" Value="{DynamicResource ThemeHoverBg}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="border" Property="Background" Value="{DynamicResource ThemeActiveToolBg}"/><Setter TargetName="border" Property="BorderBrush" Value="{DynamicResource ThemeActiveToolBorder}"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="ToggleButton" x:Key="MenuToggle"><Setter Property="Background" Value="Transparent"/><Setter Property="Foreground" Value="{DynamicResource ThemeTextPrimary}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Padding" Value="9,5"/><Setter Property="Margin" Value="1,0"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ToggleButton"><Border x:Name="border" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="border" Property="Background" Value="{DynamicResource ThemeHoverBg}"/></Trigger><Trigger Property="IsChecked" Value="True"><Setter TargetName="border" Property="Background" Value="{DynamicResource ThemeActiveToolBg}"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
    <Style x:Key="ScrollThumb" TargetType="Thumb"><Setter Property="Background" Value="{DynamicResource ThemeDividerBrush}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Thumb"><Border Background="{TemplateBinding Background}" CornerRadius="3" Margin="2"/></ControlTemplate></Setter.Value></Setter></Style>
    <Style TargetType="ScrollBar"><Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Width" Value="10"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ScrollBar"><Border Background="{TemplateBinding Background}"><Track Name="PART_Track" IsDirectionReversed="True"><Track.Thumb><Thumb Style="{StaticResource ScrollThumb}"/></Track.Thumb></Track></Border><ControlTemplate.Triggers><Trigger Property="Orientation" Value="Horizontal"><Setter TargetName="PART_Track" Property="IsDirectionReversed" Value="False"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter><Style.Triggers><Trigger Property="Orientation" Value="Horizontal"><Setter Property="Width" Value="Auto"/><Setter Property="Height" Value="10"/></Trigger></Style.Triggers></Style>
    <Style TargetType="Thumb" x:Key="ResizeThumbStyle"><Setter Property="Background" Value="{DynamicResource ThemeAccentBrush}"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Thumb"><Ellipse Fill="{TemplateBinding Background}" Width="18" Height="18" Stroke="#FFFFFF" StrokeThickness="1.8"/></ControlTemplate></Setter.Value></Setter></Style>
</Window.Resources>

<Grid x:Name="RootGrid" Background="Transparent">
<Grid x:Name="LibraryView" Visibility="Visible">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border Grid.Row="0" Background="{DynamicResource ThemeChromeBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="0,0,0,1" MouseLeftButtonDown="Header_MouseDown">
        <Grid Height="50">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center" Margin="24,0">
                <Path Data="M12 2 L2 22 L6 22 L12 10 L18 22 L22 22 Z" Fill="{DynamicResource ThemeAccentBrush}" Height="20" Stretch="Uniform" Margin="0,0,12,0"/>
                <TextBlock Text="Apex Library" FontSize="17" FontWeight="Bold" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center"/>
            </StackPanel>
            <Border Grid.Column="1" Width="280" Margin="0,0,20,0" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="10" WindowChrome.IsHitTestVisibleInChrome="True">
                <Grid>
                    <TextBlock x:Name="SearchPlaceholder" Text="Search workspaces..." Foreground="{DynamicResource ThemeTextMuted}" Padding="12,8" VerticalAlignment="Center" IsHitTestVisible="False"/>
                    <TextBox x:Name="LibrarySearchBox" Padding="12,8" VerticalContentAlignment="Center" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextChanged="LibrarySearch_TextChanged"/>
                </Grid>
            </Border>
            <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Top">
                <Button Style="{StaticResource CaptionButton}" Click="Min_Click"><Path Data="M 1 5 L 9 5" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
                <Button Style="{StaticResource CaptionButton}" x:Name="LibMaxBtn" Click="Max_Click"><Path x:Name="LibMaxIcon" Data="M 1 1 L 9 1 L 9 9 L 1 9 Z" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
                <Button Style="{StaticResource CloseCaptionButton}" Click="Close_Click"><Path Data="M 2 2 L 8 8 M 8 2 L 2 8" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
            </StackPanel>
        </Grid>
    </Border>
    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><WrapPanel x:Name="NotebookGrid" Margin="32"/></ScrollViewer>
</Grid>

<Grid x:Name="NotebookView" Visibility="Collapsed">
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>

    <Border Grid.Row="0" Background="{DynamicResource ThemeChromeBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="0,0,0,1" Panel.ZIndex="100" MouseLeftButtonDown="Header_MouseDown">
        <Grid Height="40">
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0" WindowChrome.IsHitTestVisibleInChrome="True">
                <Button Style="{StaticResource IconButton}" Click="BackToLibrary_Click" ToolTip="Back to Library" Padding="7"><Path Data="M 14 18 L 8 12 L 14 6" Stroke="{DynamicResource ThemeTextPrimary}" StrokeThickness="2.4" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Height="12" Stretch="Uniform"/></Button>
                <TextBlock x:Name="NotebookTitleText" Text="Workspace" Foreground="{DynamicResource ThemeTextPrimary}" FontWeight="Bold" FontSize="14" VerticalAlignment="Center" Margin="8,0,12,0" Cursor="Hand" MouseLeftButtonUp="NotebookTitle_Click" ToolTip="Click to rename workspace"/>

                <ToggleButton x:Name="FileMenuToggle" Style="{StaticResource MenuToggle}"><StackPanel Orientation="Horizontal"><TextBlock Text="File" FontWeight="SemiBold" FontSize="12.5"/><TextBlock Text="&#9662;" FontSize="9" Margin="4,2,0,0"/></StackPanel></ToggleButton>
                <Popup x:Name="FileMenuPopup" PlacementTarget="{Binding ElementName=FileMenuToggle}" IsOpen="{Binding IsChecked, ElementName=FileMenuToggle, Mode=TwoWay}" StaysOpen="False" AllowsTransparency="True" PopupAnimation="Fade" Placement="Bottom" VerticalOffset="4">
                    <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1" CornerRadius="14" Padding="8" MinWidth="235">
                        <StackPanel>
                            <Button Style="{StaticResource DropdownItem}" Click="ImportPdf_Click" Content="Import PDF (Ctrl+I)"/>
                            <Button Style="{StaticResource DropdownItem}" Click="ImportImage_Click" Content="Import Image Background"/>
                            <Button Style="{StaticResource DropdownItem}" Click="RemoveBackground_Click" Content="Convert to Blank Canvas"/>
                            <Button Style="{StaticResource DropdownItem}" Click="Export_Click" Content="Export Section to PDF (Ctrl+E)"/>
                            <Rectangle Height="1" Fill="{DynamicResource ThemeDividerBrush}" Margin="4,5"/>
                            <Button Style="{StaticResource DropdownItem}" Click="ClearInk_Click" Content="Clear Page Ink (Ctrl+Shift+C)" Foreground="#FB7185"/>
                        </StackPanel>
                    </Border>
                </Popup>

                <ToggleButton x:Name="CanvasMenuToggle" Style="{StaticResource MenuToggle}"><StackPanel Orientation="Horizontal"><TextBlock Text="Canvas" FontWeight="SemiBold" FontSize="12.5"/><TextBlock Text="&#9662;" FontSize="9" Margin="4,2,0,0"/></StackPanel></ToggleButton>
                <Popup x:Name="CanvasMenuPopup" PlacementTarget="{Binding ElementName=CanvasMenuToggle}" IsOpen="{Binding IsChecked, ElementName=CanvasMenuToggle, Mode=TwoWay}" StaysOpen="False" AllowsTransparency="True" PopupAnimation="Fade" Placement="Bottom" VerticalOffset="4">
                    <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1" CornerRadius="14" Padding="16" MinWidth="395">
                        <StackPanel>
                            <Grid Margin="0,0,0,12">
                                <Grid.ColumnDefinitions><ColumnDefinition Width="1.2*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                                <StackPanel Grid.Column="0" Margin="0,0,10,0">
                                    <TextBlock Text="PAGE &amp; DISPLAY SIZES" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,0,0,6"/>
                                    <Button x:Name="DisplaySizeMenuBtn" Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="6" Content="My Display (Auto)"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="10" Content="Window Viewport (1:1)"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="0" Content="Auto-Expand Infinite"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="1" Content="A4 Portrait"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="2" Content="A4 Landscape"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="3" Content="Letter Portrait"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="4" Content="Letter Landscape"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="5" Content="Legal Portrait"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="7" Content="4K Ultra HD"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="8" Content="iPad Pro"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="PageSize_Click" Tag="9" Content="1:1 Square"/>
                                </StackPanel>
                                <StackPanel Grid.Column="1" Margin="8,0,0,0">
                                    <TextBlock Text="10 GRID PATTERNS" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,0,0,6"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="0" Content="Blank Canvas"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="1" Content="Ruled Lines"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="2" Content="Narrow Ruled"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="3" Content="Square Grid"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="4" Content="Fine Grid"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="5" Content="Dotted"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="6" Content="Cross Grid"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="7" Content="Isometric"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="8" Content="Hexagonal"/>
                                    <Button Style="{StaticResource DropdownItem}" Click="GridPattern_Click" Tag="9" Content="Engineering"/>
                                </StackPanel>
                            </Grid>
                            <Rectangle Height="1" Fill="{DynamicResource ThemeDividerBrush}" Margin="0,4,0,10"/>
                            <Grid Margin="0,2"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Grid Spacing / Gap (px)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="GridGapInput" Text="40" Width="56" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>
                        </StackPanel>
                    </Border>
                </Popup>

                <ToggleButton x:Name="SettingsMenuToggle" Style="{StaticResource MenuToggle}"><StackPanel Orientation="Horizontal"><TextBlock Text="Design" FontWeight="SemiBold" FontSize="12.5"/><TextBlock Text="&#9662;" FontSize="9" Margin="4,2,0,0"/></StackPanel></ToggleButton>
                <Popup x:Name="SettingsMenuPopup" PlacementTarget="{Binding ElementName=SettingsMenuToggle}" IsOpen="{Binding IsChecked, ElementName=SettingsMenuToggle, Mode=TwoWay}" StaysOpen="False" AllowsTransparency="True" PopupAnimation="Fade" Placement="Bottom" VerticalOffset="4">
                    <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1" CornerRadius="16" Padding="16" MinWidth="350" MaxHeight="560">
                        <ScrollViewer VerticalScrollBarVisibility="Auto">
                            <StackPanel>
                                <TextBlock Text="UI DESIGN THEME PRESETS" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,0,0,6"/>
                                <WrapPanel Margin="0,0,0,8">
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="AppleLiquidGlass" Content="Liquid Glass Dark"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="LiquidGlassLight" Content="Liquid Glass Light"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="KyotoPaperMinimal" Content="Kyoto Paper"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="EInkMonochrome" Content="E-Ink Stone"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="ObsidianProStudio" Content="Obsidian Pro"/>
                                </WrapPanel>
                                <TextBlock Text="GLASS &amp; DYNAMIC ISLAND" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,6,0,6"/>
                                <WrapPanel Margin="0,0,0,6">
                                    <Button Style="{StaticResource SegmentChip}" Click="IslandMode_Click" Tag="AutoMorph" Content="Island: Auto"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="IslandMode_Click" Tag="Hidden" Content="Hidden"/>
                                </WrapPanel>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Chrome Opacity (%)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><StackPanel Grid.Column="1" Orientation="Horizontal"><Slider x:Name="GlassOpacitySlider" Minimum="45" Maximum="98" Value="86" Width="96" ValueChanged="Setting_Changed"/><TextBlock Text="{Binding Value, ElementName=GlassOpacitySlider, StringFormat=F0}" Width="34" Foreground="{DynamicResource ThemeTextPrimary}" TextAlignment="Center" VerticalAlignment="Center"/></StackPanel></Grid>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Custom Accent (Hex)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="CustomAccentHexInput" Text="" Width="74" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>

                                <TextBlock Text="WACOM / STYLUS &amp; INK ENGINE" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,12,0,6"/>
                                <CheckBox x:Name="StylusTapToggle" Content="Pen Side-Button Tap Toggles Eraser" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="PenDebugToggle" Content="Show Pen Signal Diagnostic (Island)" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="LiveSmoothToggle" Content="Live Smoothing While Writing" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="LightModeToggle" Content="Paper Default (#EDE5DC Sepia)" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="AutoFitOnOpenToggle" Content="Auto-Fit Page to Window on Open" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <TextBlock Text="POINTER" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,12,0,4"/>
<RadioButton x:Name="CursorDotRadio" GroupName="PointerStyle" Style="{StaticResource OverlayRadio}" Content="Dot (Default)" Margin="0,3" Checked="Setting_Changed"/>
<RadioButton x:Name="CursorRingRadio" GroupName="PointerStyle" Style="{StaticResource OverlayRadio}" Content="Ring" Margin="0,3" Checked="Setting_Changed"/>
<RadioButton x:Name="CursorCrossRadio" GroupName="PointerStyle" Style="{StaticResource OverlayRadio}" Content="Crosshair" Margin="0,3" Checked="Setting_Changed"/>
<RadioButton x:Name="CursorBrushRadio" GroupName="PointerStyle" Style="{StaticResource OverlayRadio}" Content="Match Brush Size" Margin="0,3" Checked="Setting_Changed"/>
<RadioButton x:Name="CursorArrowRadio" GroupName="PointerStyle" Style="{StaticResource OverlayRadio}" Content="System Arrow" Margin="0,3" Checked="Setting_Changed"/>
<TextBlock Text="Pointer Size (Dot, Ring, Crosshair)" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="12" Margin="0,8,0,0"/>
<Slider x:Name="CursorSizeSlider" Minimum="3" Maximum="28" Value="8" ValueChanged="Setting_Changed" IsMoveToPointEnabled="True"/>
<CheckBox x:Name="CursorInkToggle" Content="Pointer Uses Ink Colour" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
<TextBlock Text="Custom Pointer Colour (Hex)" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="12"/>
<TextBox x:Name="CursorHexInput" Text="#E11D48" Padding="4" Background="{DynamicResource ThemeInputBg}" Foreground="{DynamicResource ThemeTextPrimary}" TextChanged="Setting_Changed"/>
                                <CheckBox x:Name="PressureToggle" Content="Pressure Sensitivity" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="ScribbleEraseToggle" Content="Scribble to Erase (Smart)" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="StrokeEraserToggle" Content="Stroke Eraser (vs Point)" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="PenOnlyToggle" Content="Strict Palm Rejection" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="AutoExpandToggle" Content="Auto-Expand Infinite Canvas" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>

                                <TextBlock Text="INK OPACITY OVERRIDE" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,12,0,6"/>
                                <CheckBox x:Name="EnableInkOpacityToggle" Content="Custom Ink Opacity" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Opacity (%)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><StackPanel Grid.Column="1" Orientation="Horizontal"><Slider x:Name="InkOpacitySlider" Minimum="10" Maximum="100" Value="95" Width="88" ValueChanged="Setting_Changed"/><TextBox x:Name="InkOpacityInput" Text="{Binding Value, ElementName=InkOpacitySlider, Mode=OneWay, StringFormat=F0}" Width="36" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" KeyDown="InkOpacityInput_KeyDown" LostFocus="InkOpacityInput_LostFocus"/></StackPanel></Grid>

                                <TextBlock Text="LASER PROXIMITY &amp; GLOW" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="0,12,0,6"/>
                                <CheckBox x:Name="LaserProximityToggle" Content="Keep Laser While Pen Is Near Tablet" IsChecked="True" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
<CheckBox x:Name="LaserPerStrokeToggle" Content="If Above Is Off: Fade Strokes One By One" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <CheckBox x:Name="LaserPermanentToggle" Content="Permanent Laser" Margin="0,4" Checked="Setting_Changed" Unchecked="Setting_Changed"/>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Laser Core (Hex)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="LaserCoreHexInput" Text="#FFFFFF" Width="70" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Laser Glow (Hex)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="LaserGlowHexInput" Text="#A33830" Width="70" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Hold (sec)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="LaserHoldInput" Text="0.8" Width="48" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>
                                <Grid Margin="0,4"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Grid.Column="0" Text="Fade (sec)" Foreground="{DynamicResource ThemeTextPrimary}" VerticalAlignment="Center" FontSize="12"/><Border Grid.Column="1" Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="6"><TextBox x:Name="LaserFadeInput" Text="0.5" Width="48" Padding="4" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" TextChanged="Setting_Changed"/></Border></Grid>
                            </StackPanel>
                        </ScrollViewer>
                    </Border>
                </Popup>
            </StackPanel>

            <ScrollViewer Grid.Column="1" HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Disabled" Margin="8,0" WindowChrome.IsHitTestVisibleInChrome="True"><StackPanel x:Name="SectionTabsPanel" Orientation="Horizontal" VerticalAlignment="Bottom"/></ScrollViewer>

            <StackPanel Grid.Column="2" Orientation="Horizontal" Margin="0,0,10,0" WindowChrome.IsHitTestVisibleInChrome="True">
                <Button Style="{StaticResource IconButton}" Click="ToggleSidebar_Click" ToolTip="Toggle Sidebar (Ctrl+B)" Padding="8,6" Margin="2,0"><Path Data="M 2 4 L 14 4 M 2 8 L 14 8 M 2 12 L 14 12" Stroke="{DynamicResource ThemeTextPrimary}" StrokeThickness="1.5" Stretch="Uniform" Height="12"/></Button>
                <Button Style="{StaticResource IconButton}" Click="AddSection_Click" ToolTip="Add Section" Padding="8,6" Margin="2,0"><TextBlock Text="+ Section" FontWeight="SemiBold" FontSize="12" Foreground="{DynamicResource ThemeTextPrimary}"/></Button>
                <Button Style="{StaticResource IconButton}" Click="ToggleZen_Click" ToolTip="Zen Mode (H)" Padding="8,6" Margin="2,0"><Path Data="M 2 8 C 4 4, 12 4, 14 8 C 12 12, 4 12, 2 8 Z M 8 6 A 2 2 0 1 1 7.99 6 Z" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1.5" Width="13" Stretch="Uniform"/></Button>
            </StackPanel>

            <StackPanel Grid.Column="3" Orientation="Horizontal" VerticalAlignment="Top">
                <Button Style="{StaticResource CaptionButton}" Click="Min_Click"><Path Data="M 1 5 L 9 5" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
                <Button Style="{StaticResource CaptionButton}" x:Name="NoteMaxBtn" Click="Max_Click"><Path x:Name="NoteMaxIcon" Data="M 1 1 L 9 1 L 9 9 L 1 9 Z" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
                <Button Style="{StaticResource CloseCaptionButton}" Click="Close_Click"><Path Data="M 2 2 L 8 8 M 8 2 L 2 8" Stroke="{DynamicResource ThemeTextMuted}" StrokeThickness="1"/></Button>
            </StackPanel>
        </Grid>
    </Border>

    <Border x:Name="MainToolbar" Grid.Row="1" Background="{DynamicResource ThemeChromeBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="0,0,0,1" Padding="10,4" Panel.ZIndex="95">
        <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <WrapPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="UndoBtn" Style="{StaticResource IconButton}" Click="UndoBtn_Click" ToolTip="Undo (Ctrl+Z)" Padding="7,6"><Path Data="M 9 14 L 4 9 L 9 4 M 4 9 L 15 9 A 5 5 0 0 1 20 14 A 5 5 0 0 1 15 19 L 11 19" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Height="14" Stretch="Uniform"/></Button>
                <Button x:Name="RedoBtn" Style="{StaticResource IconButton}" Click="RedoBtn_Click" ToolTip="Redo (Ctrl+Y)" Padding="7,6"><Path Data="M 15 14 L 20 9 L 15 4 M 20 9 L 9 9 A 5 5 0 0 0 4 14 A 5 5 0 0 0 9 19 L 13 19" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Height="14" Stretch="Uniform"/></Button>
                <Rectangle Width="1" Height="18" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,3"/>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="PointerBtn" Checked="Tool_Checked" ToolTip="Pan / Select (Esc) — Space+Drag anywhere"><Path Data="M 6 4 L 14 24 L 17 17 L 24 14 Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="SelectBtn" Checked="Tool_Checked" ToolTip="Smart Lasso (S) — Ctrl+A selects all"><Path Data="M 4 10 C 6 4, 12 6, 18 8 C 22 10, 16 20, 10 18 C 4 16, 2 16, 4 10 Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeDashArray="3,2" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="PenBtn" IsChecked="True" Checked="Tool_Checked" ToolTip="Pro Pen (P) — Shift for Shapes"><Path Data="M 18 4 L 20 6 L 9 17 L 4 18 L 5 13 Z M 16 6 L 18 8" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="HighlightBtn" Checked="Tool_Checked" ToolTip="Highlighter (M)"><Path Data="M 16 4 L 20 8 L 8 20 L 2 20 L 2 14 Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="LaserBtn" Checked="Tool_Checked" ToolTip="Neon Laser (L) — Live Proximity Glow"><Path Data="M 7 17 L 15 9 A 2 2 0 0 1 18 12 L 10 20 A 2 2 0 0 1 7 17 Z" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <RadioButton Style="{StaticResource GlassTool}" x:Name="EraserBtn" Checked="Tool_Checked" ToolTip="Smart Eraser (E) — Or Wacom Side Button"><Path Data="M 18 4 L 22 8 L 12 18 L 6 12 Z M 12 18 L 2 18" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" StrokeThickness="2" StrokeLineJoin="Round" Fill="Transparent" Height="15" Stretch="Uniform"/></RadioButton>
                <Rectangle Width="1" Height="18" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,3"/>
                <Button x:Name="QuickInk1" Style="{StaticResource IconButton}" Padding="4" Click="QuickInk_Click" MouseRightButtonUp="QuickInk_RightClick" ToolTip="Quick Ink 1 (Right-click to save)"><Ellipse x:Name="QuickInk1Dot" Width="15" Height="15" Fill="#1D4473" Stroke="#45FFFFFF" StrokeThickness="1"/></Button>
                <Button x:Name="QuickInk2" Style="{StaticResource IconButton}" Padding="4" Click="QuickInk_Click" MouseRightButtonUp="QuickInk_RightClick" ToolTip="Quick Ink 2 (Right-click to save)"><Ellipse x:Name="QuickInk2Dot" Width="15" Height="15" Fill="#A33830" Stroke="#45FFFFFF" StrokeThickness="1"/></Button>
                <Button x:Name="QuickInk3" Style="{StaticResource IconButton}" Padding="4" Click="QuickInk_Click" MouseRightButtonUp="QuickInk_RightClick" ToolTip="Quick Ink 3 (Right-click to save)"><Ellipse x:Name="QuickInk3Dot" Width="15" Height="15" Fill="#3B3530" Stroke="#45FFFFFF" StrokeThickness="1"/></Button>
                <Button x:Name="ColorBtn" Style="{StaticResource IconButton}" Click="ColorBtn_Click" ToolTip="Full Ink &amp; Canvas Spectrum" Margin="2,0" Padding="5">
                    <StackPanel Orientation="Horizontal"><Ellipse x:Name="ActiveColorIndicator" Width="18" Height="18" Fill="#1D4473" Stroke="#70FFFFFF" StrokeThickness="1.5"/><TextBlock Text="&#9662;" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="9" Margin="5,2,0,0" VerticalAlignment="Center"/></StackPanel>
                </Button>
                <Popup x:Name="ColorPopup" StaysOpen="False" AllowsTransparency="True" PopupAnimation="Fade" PlacementTarget="{Binding ElementName=ColorBtn}" Placement="Bottom" VerticalOffset="6">
                    <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1" CornerRadius="16" Padding="16">
                        <StackPanel>
                            <TextBlock Text="PRO INK SPECTRUM (Ctrl+1..0)" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10.5" FontWeight="Bold" Margin="0,0,0,8"/>
                            <WrapPanel Width="248" x:Name="PaletteGrid"/>
                            <TextBlock Text="CUSTOM INK HEX" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10.5" FontWeight="Bold" Margin="0,10,0,4"/>
                            <TextBox x:Name="CustomInkHex" Width="130" HorizontalAlignment="Left" Background="{DynamicResource ThemeInputBg}" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="1" BorderBrush="{DynamicResource ThemeDividerBrush}" Padding="6" TextChanged="CustomInkHex_TextChanged"/>
                            <TextBlock Text="EYE-COMFORT PAPER &amp; NIGHT CANVASES" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10.5" FontWeight="Bold" Margin="0,14,0,8"/>
                            <WrapPanel Width="248" x:Name="BgPaletteGrid"/>
                            <TextBlock Text="CUSTOM CANVAS HEX" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10.5" FontWeight="Bold" Margin="0,10,0,4"/>
                            <TextBox x:Name="CustomBgHex" Width="130" HorizontalAlignment="Left" Background="{DynamicResource ThemeInputBg}" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="1" BorderBrush="{DynamicResource ThemeDividerBrush}" Padding="6" TextChanged="CustomBgHex_TextChanged"/>
                        </StackPanel>
                    </Border>
                </Popup>
                <Rectangle Width="1" Height="18" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,3"/>
                <Slider x:Name="SizeSlider" Minimum="0.5" Maximum="50" Value="2.8" Width="78" Margin="3,0" ValueChanged="Size_Changed" IsMoveToPointEnabled="True"/>
                <TextBox x:Name="SizeInput" Text="{Binding Value, ElementName=SizeSlider, Mode=OneWay, StringFormat=F1}" Width="32" TextAlignment="Center" VerticalAlignment="Center" Margin="2,0" FontWeight="Bold" FontSize="12" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" KeyDown="SizeInput_KeyDown" LostFocus="SizeInput_LostFocus"/>
            </WrapPanel>

            <Border x:Name="DynamicIslandBorder" Grid.Column="2" Background="{DynamicResource ThemeIslandBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1.1" CornerRadius="16" Padding="8,2" VerticalAlignment="Center">
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <Ellipse x:Name="IslandSectionDot" Width="7" Height="7" Fill="#1D4473" Margin="2,0,5,0" VerticalAlignment="Center"/>
                    <Button Style="{StaticResource IconButton}" Click="PrevPage_Click" Padding="5,3" ToolTip="Previous Page (Ctrl+Left)"><Path Data="M 6 10 L 2 6 L 6 2" Stroke="{DynamicResource ThemeTextPrimary}" StrokeThickness="1.8" Fill="Transparent" Stretch="Uniform" Width="5" Height="9"/></Button>
                    <TextBox x:Name="PageNumberInput" Text="1" Width="24" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" TextAlignment="Center" VerticalAlignment="Center" FontWeight="Bold" FontSize="12" KeyDown="PageNumberInput_KeyDown" LostFocus="PageNumberInput_LostFocus"/>
                    <TextBlock x:Name="TotalPagesText" Text="/ 1" Foreground="{DynamicResource ThemeTextMuted}" VerticalAlignment="Center" FontSize="11.5" Margin="0,0,2,0" FontWeight="SemiBold"/>
                    <Button Style="{StaticResource IconButton}" Click="NextPage_Click" Padding="5,3" ToolTip="Next Page (Ctrl+Right)"><Path Data="M 2 10 L 6 6 L 2 2" Stroke="{DynamicResource ThemeTextPrimary}" StrokeThickness="1.8" Fill="Transparent" Stretch="Uniform" Width="5" Height="9"/></Button>
                    <Rectangle Width="1" Height="14" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,0"/>
                    <Border x:Name="IslandActivityPill" Visibility="Collapsed" Background="{DynamicResource ThemeActiveToolBg}" BorderBrush="{DynamicResource ThemeActiveToolBorder}" BorderThickness="1" CornerRadius="9" Padding="6,1" Margin="0,0,6,0" RenderTransformOrigin="0.5,0.5">
                        <Border.RenderTransform><ScaleTransform x:Name="IslandPulseScale" ScaleX="1" ScaleY="1"/></Border.RenderTransform>
                        <StackPanel Orientation="Horizontal"><Ellipse x:Name="IslandActivityDot" Width="6" Height="6" Fill="#38BDF8" Margin="0,0,4,0" VerticalAlignment="Center"/><TextBlock x:Name="IslandActivityText" Text="Saved" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="10.5" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
                    </Border>
                    <Ellipse x:Name="IslandToolDot" Width="7" Height="7" Fill="#1D4473" Margin="0,0,5,0" VerticalAlignment="Center"/>
                    <TextBlock x:Name="IslandToolText" Text="Pen · 2.8" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="11.5" FontWeight="Medium" VerticalAlignment="Center"/>
                    <Rectangle Width="1" Height="14" Fill="{DynamicResource ThemeDividerBrush}" Margin="6,0"/>
                    <Button Style="{StaticResource IconButton}" Click="ZoomOut_Click" Padding="5,1" ToolTip="Zoom Out"><TextBlock Text="&#8722;" Foreground="{DynamicResource ThemeTextPrimary}" FontWeight="Bold" FontSize="13.5" VerticalAlignment="Center"/></Button>
                    <TextBox x:Name="ZoomPercentInput" Text="100%" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" VerticalAlignment="Center" FontWeight="Bold" FontSize="11.5" Width="42" TextAlignment="Center" KeyDown="ZoomPercentInput_KeyDown" LostFocus="ZoomPercentInput_LostFocus"/>
                    <Button Style="{StaticResource IconButton}" Click="ZoomIn_Click" Padding="5,1" ToolTip="Zoom In"><TextBlock Text="+" Foreground="{DynamicResource ThemeTextPrimary}" FontWeight="Bold" FontSize="13.5" VerticalAlignment="Center"/></Button>
                    <Rectangle Width="1" Height="14" Fill="{DynamicResource ThemeDividerBrush}" Margin="5,0"/>
                    <ToggleButton x:Name="IslandExpandToggle" Style="{StaticResource MenuToggle}" Padding="5,3" ToolTip="Expand / Close Controls">
                        <Path Data="M 2 4 L 6 8 L 10 4" Stroke="{DynamicResource ThemeTextPrimary}" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="9" Stretch="Uniform"/>
                    </ToggleButton>
                    <Popup x:Name="DynamicIslandPopup" PlacementTarget="{Binding ElementName=DynamicIslandBorder}" IsOpen="{Binding IsChecked, ElementName=IslandExpandToggle, Mode=TwoWay}" StaysOpen="False" AllowsTransparency="True" PopupAnimation="Fade" Placement="Bottom" VerticalOffset="6">
                        <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1.2" CornerRadius="16" Padding="12" MinWidth="360">
                            <StackPanel>
                                <TextBlock Text="PAGE, ASPECT &amp; ZOOM" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="2,0,0,6"/>
                                <WrapPanel Orientation="Horizontal" Margin="0,0,0,8">
                                    <Button Style="{StaticResource SegmentChip}" Click="AddPage_Click" Content="+ New Page"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ResetZoom100_Click" Content="100% Native"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="FitZoom_Click" Content="Fit Screen (F)"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="PageSize_Click" Tag="6" Content="My Display"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="PageSize_Click" Tag="10" Content="Viewport 1:1"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="PageSize_Click" Tag="1" Content="A4"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="PageSize_Click" Tag="0" Content="Infinite"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="Export_Click" Content="Export PDF"/>
                                </WrapPanel>
                                <TextBlock Text="DESIGN THEME" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10" FontWeight="Bold" Margin="2,2,0,6"/>
                                <WrapPanel Orientation="Horizontal">
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="AppleLiquidGlass" Content="Glass Dark"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="LiquidGlassLight" Content="Glass Light"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="KyotoPaperMinimal" Content="Kyoto Paper"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="EInkMonochrome" Content="E-Ink Stone"/>
                                    <Button Style="{StaticResource SegmentChip}" Click="ThemePreset_Click" Tag="ObsidianProStudio" Content="Obsidian Pro"/>
                                </WrapPanel>
                            </StackPanel>
                        </Border>
                    </Popup>
                    <Button Style="{StaticResource IconButton}" Click="CycleUiTheme_Click" Padding="5,3" ToolTip="Cycle UI Theme"><Path Data="M 8 2 A 6 6 0 1 0 14 8 A 2 2 0 0 1 12 10 L 10 10 A 2 2 0 0 0 8 12 A 2 2 0 0 1 6 14" Stroke="{DynamicResource ThemeAccentBrush}" StrokeThickness="1.6" Width="12" Stretch="Uniform"/></Button>
                </StackPanel>
            </Border>
        </Grid>
    </Border>

    <Grid Grid.Row="2">
        <Grid.ColumnDefinitions><ColumnDefinition x:Name="SidebarColumn" Width="210"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
        <Border Grid.Column="0" Background="{DynamicResource ThemeChromeBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="0,0,1,0">
            <DockPanel>
                <Button DockPanel.Dock="Bottom" Style="{StaticResource IconButton}" Click="AddPage_Click" Margin="14" Padding="10"><StackPanel Orientation="Horizontal"><TextBlock Text="+" Foreground="{DynamicResource ThemeAccentBrush}" FontWeight="Bold" FontSize="16" Margin="0,0,8,0" VerticalAlignment="Center"/><TextBlock Text="Add Page" Foreground="{DynamicResource ThemeTextPrimary}" FontWeight="SemiBold" FontSize="13" VerticalAlignment="Center"/></StackPanel></Button>
                <ScrollViewer x:Name="ThumbScroll" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="PageThumbPanel" Margin="14"/></ScrollViewer>
            </DockPanel>
        </Border>

        <Grid Grid.Column="1">
            <ScrollViewer x:Name="MainScroll" HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto" PanningMode="Both"
                PreviewMouseWheel="MainScroll_PreviewMouseWheel" SizeChanged="MainScroll_SizeChanged"
                PreviewMouseDown="MainScroll_PreviewMouseDown" PreviewMouseMove="MainScroll_PreviewMouseMove" PreviewMouseUp="MainScroll_PreviewMouseUp" LostMouseCapture="MainScroll_LostMouseCapture"
                Background="Transparent" Panel.ZIndex="10">
                <Grid x:Name="Workspace" HorizontalAlignment="Left" VerticalAlignment="Top" Background="Transparent" Margin="20" SnapsToDevicePixels="True" UseLayoutRounding="True">
                    <Grid.LayoutTransform><ScaleTransform x:Name="ZoomTransform" ScaleX="1" ScaleY="1"/></Grid.LayoutTransform>
                    <Grid x:Name="CanvasWrapper" HorizontalAlignment="Left" VerticalAlignment="Top" SnapsToDevicePixels="True">
                        <Border x:Name="PageHost" HorizontalAlignment="Left" VerticalAlignment="Top" Background="#EDE5DC" BorderBrush="#26000000" BorderThickness="1" ClipToBounds="True" SnapsToDevicePixels="True" UseLayoutRounding="True">
                            <Grid>
                                <Image x:Name="PdfImage" Stretch="Fill" RenderOptions.BitmapScalingMode="HighQuality" Visibility="Collapsed"/>
                                <Image x:Name="BgImage" Stretch="Fill" RenderOptions.BitmapScalingMode="HighQuality" Visibility="Collapsed"/>
                            </Grid>
                        </Border>
                        <AdornerDecorator>
                            <local:SmoothInkCanvas x:Name="MainInkCanvas" Background="Transparent" UseCustomCursor="True" Cursor="Arrow" Focusable="True"
                                Stylus.IsFlicksEnabled="False" Stylus.IsPressAndHoldEnabled="False" Stylus.IsTapFeedbackEnabled="False" Stylus.IsTouchFeedbackEnabled="False"
                                PreviewStylusDown="InkCanvas_PreviewStylusDown" PreviewStylusUp="InkCanvas_PreviewStylusUp" PreviewStylusMove="InkCanvas_PreviewStylusMove" StylusOutOfRange="InkCanvas_StylusOutOfRange" LostStylusCapture="InkCanvas_LostStylusCapture"
                                PreviewMouseDown="MainInkCanvas_PreviewMouseDown" PreviewMouseMove="MainInkCanvas_PreviewMouseMove"
                                MouseMove="MainInkCanvas_MouseMove" MouseLeave="MainInkCanvas_MouseLeave" MouseEnter="MainInkCanvas_MouseEnter"
                                PreviewMouseRightButtonDown="MainInkCanvas_PreviewMouseRightButtonDown" PreviewMouseRightButtonUp="MainInkCanvas_PreviewMouseRightButtonUp" LostMouseCapture="MainInkCanvas_LostMouseCapture" Panel.ZIndex="10"/>
                        </AdornerDecorator>
                        <local:LaserInkCanvasControl x:Name="LaserInkCanvas" Background="Transparent" UseCustomCursor="True" Cursor="Arrow" IsHitTestVisible="False" Panel.ZIndex="15"
                            Stylus.IsFlicksEnabled="False" Stylus.IsPressAndHoldEnabled="False" Stylus.IsTapFeedbackEnabled="False" Stylus.IsTouchFeedbackEnabled="False"
                            PreviewStylusDown="LaserInkCanvas_PreviewStylusDown" PreviewStylusMove="LaserInkCanvas_PreviewStylusMove" PreviewMouseMove="LaserInkCanvas_PreviewMouseMove" PreviewStylusUp="LaserInkCanvas_PreviewStylusUp" LostStylusCapture="LaserInkCanvas_LostStylusCapture"
                            PreviewMouseDown="LaserInkCanvas_PreviewMouseDown" PreviewMouseUp="LaserInkCanvas_PreviewMouseUp" LostMouseCapture="LaserInkCanvas_LostMouseCapture"
                            MouseMove="MainInkCanvas_MouseMove" MouseLeave="MainInkCanvas_MouseLeave" StylusLeave="LaserInkCanvas_StylusLeave"/>
                        <Thumb x:Name="CornerResizer" Style="{StaticResource ResizeThumbStyle}" HorizontalAlignment="Right" VerticalAlignment="Bottom" Margin="0,0,-9,-9" Cursor="SizeNWSE" DragDelta="CornerResizer_DragDelta" Panel.ZIndex="20" ToolTip="Drag to resize canvas"/>
                    </Grid>
                    <Canvas x:Name="CursorCanvas" IsHitTestVisible="False" Panel.ZIndex="999"><Ellipse x:Name="CustomDotCursor" Visibility="Hidden" IsHitTestVisible="False"/></Canvas>
                </Grid>
            </ScrollViewer>

            <Grid x:Name="ExportOverlay" Visibility="Collapsed" Background="#B2000000" Panel.ZIndex="2000">
                <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1.2" CornerRadius="22" Padding="36" HorizontalAlignment="Center" VerticalAlignment="Center" MinWidth="440">
                    <StackPanel>
                        <TextBlock Text="Export Section to PDF" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="21" FontWeight="Bold" Margin="0,0,0,20"/>
                        <TextBlock Text="EXPORT MODE" Foreground="{DynamicResource ThemeTextMuted}" FontSize="10.5" FontWeight="Bold" Margin="0,0,0,10"/>
                        <RadioButton x:Name="ExportBothRadio" Style="{StaticResource OverlayRadio}" Content="Both (Background + Ink)" IsChecked="True" Margin="0,5"/>
                        <RadioButton x:Name="ExportBgRadio" Style="{StaticResource OverlayRadio}" Content="Background Only (Clean Canvas)" Margin="0,5"/>
                        <RadioButton x:Name="ExportInkRadio" Style="{StaticResource OverlayRadio}" Content="Ink Annotations Only" Margin="0,5"/>
                        <CheckBox x:Name="OptimizeExportToggle" Content="Optimize Vectors (Smaller File Size)" IsChecked="True" Margin="0,14,0,0"/>
                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,24,0,0">
                            <Button Style="{StaticResource DropdownItem}" Click="ExportCancel_Click" Content="Cancel" Margin="0,0,12,0" Padding="18,10"/>
                            <Button Background="{DynamicResource ThemeAccentBrush}" Foreground="White" FontWeight="Bold" Cursor="Hand" Click="ExportConfirm_Click" Content="Export Document" Padding="20,10"><Button.Template><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}" CornerRadius="10" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border></ControlTemplate></Button.Template></Button>
                        </StackPanel>
                    </StackPanel>
                </Border>
            </Grid>

            <Grid x:Name="RenameOverlay" Visibility="Collapsed" Background="#B2000000" Panel.ZIndex="2000">
                <Border Background="{DynamicResource ThemePopoverBg}" BorderBrush="{DynamicResource ThemeRimBrush}" BorderThickness="1.2" CornerRadius="22" Padding="36" HorizontalAlignment="Center" VerticalAlignment="Center" MinWidth="400">
                    <StackPanel>
                        <TextBlock x:Name="RenameTitle" Text="Rename" Foreground="{DynamicResource ThemeTextPrimary}" FontSize="21" FontWeight="Bold" Margin="0,0,0,18"/>
                        <Border Background="{DynamicResource ThemeInputBg}" BorderBrush="{DynamicResource ThemeDividerBrush}" BorderThickness="1" CornerRadius="10" Margin="0,0,0,26"><TextBox x:Name="RenameInput" Background="Transparent" Foreground="{DynamicResource ThemeTextPrimary}" CaretBrush="{DynamicResource ThemeTextPrimary}" BorderThickness="0" Padding="12" FontSize="15"/></Border>
                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                            <Button Style="{StaticResource DropdownItem}" Click="RenameCancel_Click" Content="Cancel" Margin="0,0,12,0" Padding="18,10"/>
                            <Button Background="{DynamicResource ThemeAccentBrush}" Foreground="White" FontWeight="Bold" Cursor="Hand" Click="RenameOk_Click" Content="Save Changes" Padding="20,10"><Button.Template><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}" CornerRadius="10" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border></ControlTemplate></Button.Template></Button>
                        </StackPanel>
                    </StackPanel>
                </Border>
            </Grid>
        </Grid>
    </Grid>
</Grid>
</Grid>
</Window>
ANYDRAW_EOF

cat > MainWindow.xaml.cs << 'ANYDRAW_EOF'
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;
using System.Windows.Input.StylusPlugIns;
using System.Windows.Ink;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using Microsoft.Win32;
using Windows.Storage;
using Windows.Storage.Streams;
using PdfSharp.Pdf;
using PdfSharp.Pdf.IO;
using PdfSharp.Drawing;

namespace TeachingAnnotator
{
    public class SmoothStylusPlugin : StylusPlugIn
    {
        private readonly object _lock = new object();
        private Point _lastSmoothed;
        private bool _hasPoint = false;
        public volatile bool SmoothingEnabled = true;
        public volatile bool IsInkMode = true;
        public volatile bool RawBarrelDown = false;

        private static bool HasRawBarrel(StylusPointCollection pts)
        {
            if (pts == null || pts.Count == 0) return false;
            for (int i = 0; i < pts.Count; i++)
            {
                var p = pts[i];
                if (p.HasProperty(StylusPointProperties.BarrelButton) && p.GetPropertyValue(StylusPointProperties.BarrelButton) != 0) return true;
                if (p.HasProperty(StylusPointProperties.SecondaryTipButton) && p.GetPropertyValue(StylusPointProperties.SecondaryTipButton) != 0) return true;
            }
            return false;
        }

        private Vector _prevStep, _tangent;
        private float _pressure;

        protected override void OnStylusDown(RawStylusInput input)
        {
            var pts = input.GetStylusPoints();
            RawBarrelDown = HasRawBarrel(pts);
            lock (_lock)
            {
                _hasPoint = pts != null && pts.Count > 0;
                if (_hasPoint) { _lastSmoothed = (Point)pts[pts.Count - 1]; _pressure = pts[pts.Count - 1].PressureFactor; _prevStep = _tangent = new Vector(); }
            }
            base.OnStylusDown(input);
        }

        protected override void OnStylusMove(RawStylusInput input) { RawBarrelDown = HasRawBarrel(input.GetStylusPoints()); Process(input, false); base.OnStylusMove(input); }
        protected override void OnStylusUp(RawStylusInput input) { RawBarrelDown = false; Process(input, true); lock (_lock) { _hasPoint = false; } base.OnStylusUp(input); }

        private void Process(RawStylusInput input, bool isUp)
        {
            var raw = input.GetStylusPoints();
            if (!SmoothingEnabled || !IsInkMode || RawBarrelDown || raw == null || raw.Count == 0) return;
            lock (_lock)
            {
                if (!_hasPoint) return;
                var result = new StylusPointCollection(raw.Description);
                for (int i = 0; i < raw.Count; i++)
                {
                    var rp = raw[i];
                    Point p0 = _lastSmoothed, target = (Point)rp;
                    double a = Math.Clamp(0.22 + (target - p0).Length * 0.035, 0.22, 0.65);
                    if (isUp && i == raw.Count - 1) a = 1.0; // end exactly where the pen lifted
                    Point p1 = p0 + (target - p0) * a;
                    float pr1 = Math.Clamp(0.4f * rp.PressureFactor + 0.6f * _pressure, 0.02f, 1f);
                    result.Add(CloneAt(rp, p1.X, p1.Y, pr1));
                    _lastSmoothed = p1; _pressure = pr1;
                }
                input.SetStylusPoints(result);
            }
        }

        private static StylusPoint CloneAt(StylusPoint t, double x, double y, float p) { var sp = t; sp.X = x; sp.Y = y; sp.PressureFactor = p; return sp; }
    }

    public class SmoothInkCanvas : InkCanvas
    {
        public SmoothStylusPlugin SmoothPlugin { get; } = new SmoothStylusPlugin();

        protected override void OnStrokeCollected(InkCanvasStrokeCollectedEventArgs e)
        {
            if (SmoothPlugin.SmoothingEnabled && e.Stroke.StylusPoints.Count > 4) Polish(e.Stroke);
            base.OnStrokeCollected(e);
        }

        private static void Polish(Stroke stroke)
        {
            var points = stroke.StylusPoints.Clone();
            int n = points.Count;
            var keep = new bool[n];
            for (int i = 3; i < n - 3; i++)
            {
                Vector a = (Point)points[i] - (Point)points[i - 3], b = (Point)points[i + 3] - (Point)points[i];
                keep[i] = a.Length > 3 && b.Length > 3 && Math.Abs(Vector.AngleBetween(a, b)) > 65;
            }
            for (int pass = 0; pass < 3; pass++)
            {
                var source = points.Clone();
                for (int i = 1; i < n - 1; i++)
                {
                    if (keep[i]) continue;
                    var p = points[i];
                    p.X = 0.25 * source[i - 1].X + 0.5 * source[i].X + 0.25 * source[i + 1].X;
                    p.Y = 0.25 * source[i - 1].Y + 0.5 * source[i].Y + 0.25 * source[i + 1].Y;
                    points[i] = p;
                }
            }
            stroke.StylusPoints = points;
        }
        public SmoothInkCanvas() : base()
        {
            int idx = this.StylusPlugIns.IndexOf(this.DynamicRenderer);
            if (idx >= 0) this.StylusPlugIns.Insert(idx, SmoothPlugin); else this.StylusPlugIns.Add(SmoothPlugin);
        }
    }

    // LIVE neon glow while dragging (no white-only phase, zero DropShadowEffect shader lag!)
    public class LaserDynamicRenderer : DynamicRenderer
    {
        private readonly object _penLock = new object();
        private Color _glowColor = Color.FromRgb(163, 56, 48);
        private Color _coreColor = Colors.White;
        private Pen _glowPen, _corePen;
        private double _cachedWidth = -1;
        private Color _cachedGlow, _cachedCore;

        public void SetColors(Color core, Color glow) { lock (_penLock) { _coreColor = core; _glowColor = glow; } }

        protected override void OnDraw(DrawingContext dc, StylusPointCollection pts, Geometry geometry, Brush fillBrush)
        {
            if (pts == null || pts.Count == 0) return;
            Pen glow, core;
            double w = Math.Max(1.5, this.DrawingAttributes.Width);
            lock (_penLock)
            {
                if (_glowPen == null || Math.Abs(w - _cachedWidth) > 0.05 || _cachedGlow != _glowColor || _cachedCore != _coreColor)
                {
                    _cachedWidth = w; _cachedGlow = _glowColor; _cachedCore = _coreColor;
                    _glowPen = new Pen(new SolidColorBrush(Color.FromArgb(110, _glowColor.R, _glowColor.G, _glowColor.B)), w * 2.6) { StartLineCap = PenLineCap.Round, EndLineCap = PenLineCap.Round, LineJoin = PenLineJoin.Round };
                    _glowPen.Freeze();
                    _corePen = new Pen(new SolidColorBrush(_coreColor), w) { StartLineCap = PenLineCap.Round, EndLineCap = PenLineCap.Round, LineJoin = PenLineJoin.Round };
                    _corePen.Freeze();
                }
                glow = _glowPen; core = _corePen;
            }
            if (pts.Count == 1) { Point p = (Point)pts[0]; dc.DrawEllipse(glow.Brush, null, p, glow.Thickness * 0.5, glow.Thickness * 0.5); dc.DrawEllipse(core.Brush, null, p, core.Thickness * 0.5, core.Thickness * 0.5); return; }
            var sg = new StreamGeometry();
            using (var ctx = sg.Open()) { ctx.BeginFigure((Point)pts[0], false, false); for (int i = 1; i < pts.Count; i++) ctx.LineTo((Point)pts[i], true, true); }
            sg.Freeze();
            dc.DrawGeometry(null, glow, sg);
            dc.DrawGeometry(null, core, sg);
        }
    }

    public class LaserInkCanvasControl : InkCanvas
    {
        public LaserDynamicRenderer LaserRenderer { get; } = new LaserDynamicRenderer();
        public LaserInkCanvasControl() : base() { this.DynamicRenderer = LaserRenderer; }
    }

    public class NotePage { public string Id { get; set; } = Guid.NewGuid().ToString("N"); public string Kind { get; set; } = "Blank"; public string PdfFileName { get; set; } public int PdfPageIndex { get; set; } public double PdfWidth { get; set; } public double PdfHeight { get; set; } public string ImageFileName { get; set; } public double ImageWidth { get; set; } public double ImageHeight { get; set; } public string BgColor { get; set; } = "#EDE5DC"; public int GridPattern { get; set; } = 1; public double GridGap { get; set; } = 40.0; public int PageSizePreset { get; set; } = 6; public double CustomPageWidth { get; set; } public double CustomPageHeight { get; set; } }
    public class Section { public string Id { get; set; } = Guid.NewGuid().ToString("N"); public string Title { get; set; } = "Section 1"; public string Color { get; set; } = "#1D4473"; public List<NotePage> Pages { get; set; } = new List<NotePage>(); }
    public class Notebook { public string Id { get; set; } = Guid.NewGuid().ToString("N"); public string Title { get; set; } = "Daily Journal"; public string CoverColor { get; set; } = "#1D4473"; public DateTime Modified { get; set; } = DateTime.Now; public List<Section> Sections { get; set; } = new List<Section>(); }
    public class Library { public List<Notebook> Notebooks { get; set; } = new List<Notebook>(); }
    public class UndoAction { public StrokeCollection Added { get; set; } public StrokeCollection Removed { get; set; } }
    internal class LaserStrokeMeta { public Stroke Stroke { get; set; } public Color BaseColor { get; set; } public double AccumulatedSeconds { get; set; } }

    public class AppSettings
    {
        public int SettingsSchemaVersion { get; set; } = 0;
        public string UiThemeId { get; set; } = "AppleLiquidGlass";
        public string DynamicIslandMode { get; set; } = "AutoMorph";
        public double GlassOpacityPercent { get; set; } = 86.0;
        public string CustomAccentHex { get; set; } = "";
        public bool StylusTapToggleEraser { get; set; } = false;
        public bool PenSignalDiagnostic { get; set; } = false;
        public bool LiveSmoothingEnabled { get; set; } = true;
        public string ActiveTool { get; set; } = "Pen";
        public string PenColor { get; set; } = "#1D4473";
        public string HighlightColor { get; set; } = "#E8C56E";
        public double PenSize { get; set; } = 2.8;
        public double HighlightSize { get; set; } = 16.0;
        public double LaserSize { get; set; } = 6.0;
        public string CustomInkHexStr { get; set; } = "";
        public string CustomBgHexStr { get; set; } = "";
        public string QuickInk1 { get; set; } = "#1D4473";
        public string QuickInk2 { get; set; } = "#A33830";
        public string QuickInk3 { get; set; } = "#3B3530";
        public string LaserCoreColor { get; set; } = "#FFFFFF";
        public string LaserGlowColor { get; set; } = "#A33830";
        public double LaserHoldDelay { get; set; } = 0.8;
        public double LaserFadeDuration { get; set; } = 0.5;
        public bool LaserPermanent { get; set; } = false;
        public string LaserProximityMode { get; set; } = "HoldWhileInProximity";
        public bool PressureEnabled { get; set; } = true;
        public bool StrokeEraserEnabled { get; set; } = true;
        public bool PenOnly { get; set; } = true;
        public bool ScribbleEraseEnabled { get; set; } = true;
        public bool AutoExpandInfinite { get; set; } = true;
        public bool AutoFitOnOpen { get; set; } = true;
        public bool LightMode { get; set; } = true;
        public bool HideSystemCursor { get; set; } = true;
        public string CursorStyle { get; set; } = "Dot";
        public double CursorSize { get; set; } = 8.0;
        public bool CursorUsesInk { get; set; } = true;
        public string CursorHex { get; set; } = "#E11D48";
        public bool EnableCustomOpacity { get; set; } = false;
        public double CustomOpacityValue { get; set; } = 95.0;
    }

    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern IntPtr MonitorFromWindow(IntPtr hwnd, uint dwFlags);
        [DllImport("user32.dll", CharSet = CharSet.Auto)] private static extern bool GetMonitorInfo(IntPtr hMonitor, ref MONITORINFOEX lpmi);
        [DllImport("dwmapi.dll")] private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)] private struct MONITORINFOEX { public int cbSize; public RECT rcMonitor; public RECT rcWork; public uint dwFlags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string szDevice; }
        [StructLayout(LayoutKind.Sequential)] private struct RECT { public int Left, Top, Right, Bottom; }

        private const int WM_TABLET_QUERYSYSTEMGESTURESTATUS = 0x02CC;
        private const int DISABLE_PEN_GESTURES = 0x00000001 | 0x00000008 | 0x00000010 | 0x00010000;

        private Library _library = new Library();
        private AppSettings _settings = new AppSettings();
        private Notebook _activeNotebook; private Section _activeSection; private NotePage _activePage;
        private readonly string _root;
        private double _zoom = 1.0, _penSize = 2.8, _highlightSize = 16.0, _laserSize = 6.0, _pdfDisplayW = 1123, _pdfDisplayH = 794, _panScrollX, _panScrollY;
        private bool _appLoaded, _isUpdatingUI, _isSmoothing, _penInRange, _isLaserDrawing, _isManualErasing, _spaceDown, _isPanning, _isAltCloning;
        private long _pageSwitchToken;
        private int _gridPattern = 1;
        private Color _penColor, _highlightColor, _laserColor, _laserCoreColor, _laserGlowColor;
        private DateTime _lastLaserActivityUtc = DateTime.UtcNow;
        private Point _panStart, _dragStartPoint;

        private readonly DispatcherTimer _laserHoldTimer, _laserPerStrokeTimer, _pdfQualityTimer, _saveDebounce, _thumbRenderTimer, _islandPulseTimer;
        private readonly List<LaserStrokeMeta> _laserStrokes = new List<LaserStrokeMeta>();
        private readonly Stack<UndoAction> _undo = new Stack<UndoAction>(), _redo = new Stack<UndoAction>();
        private bool _isUndoRedoActive;
        private StrokeCollection _liveStrokesBeforeMove, _clonedStrokesBeforeMove, _copied = new StrokeCollection();

        private readonly SemaphoreSlim _thumbGate = new SemaphoreSlim(2, 2);
        private readonly Dictionary<string, Windows.Data.Pdf.PdfDocument> _pdfCache = new Dictionary<string, Windows.Data.Pdf.PdfDocument>();
        private readonly Dictionary<string, RenderTargetBitmap> _thumbCache = new Dictionary<string, RenderTargetBitmap>();
        private readonly Dictionary<string, Image> _thumbImages = new Dictionary<string, Image>();
        private Action<string> _renameCallback;
        private readonly Random _rng = new Random();
        private readonly string[] _covers = { "#1D4473", "#28332B", "#6B4226", "#5F4B8B", "#3B3530", "#0F766E", "#A33830", "#475569" };
        private readonly string[] _themeOrder = { "AppleLiquidGlass", "LiquidGlassLight", "KyotoPaperMinimal", "EInkMonochrome", "ObsidianProStudio" };
        private readonly (string Hex, string Name)[] _proInks = { ("#1D4473", "Eye-Comfort Whiteboard Dark Blue"), ("#164078", "Classic Dry-Erase Dark Blue"), ("#3B3530", "Warm Espresso Charcoal"), ("#A33830", "Soft Crimson Marker"), ("#28332B", "Deep Forest Ink"), ("#6B635B", "Warm Graphite Pencil"), ("#B86B4B", "Terracotta Accent"), ("#E8C56E", "Muted Amber Highlighter"), ("#60827D", "Muted Sage Teal"), ("#7CA5D6", "Night Chalk Blue"), ("#D6CFC5", "Night Warm Chalk"), ("#E29578", "Night Soft Coral"), ("#8AB17D", "Night Soft Sage"), ("#B392AC", "Night Muted Plum") };
        private readonly (string Hex, string Name)[] _paperCanvases = { ("#EDE5DC", "Warm Diary Parchment (Sepia)"), ("#DCE7D9", "Soft Sage Ledger"), ("#E7E6E2", "Kindle E-Ink Stone"), ("#DFE6ED", "Morning Mist Slate"), ("#EAE2DF", "Cotton Clay (Zero Yellow)"), ("#F2ECE4", "Clean Cream Notebook"), ("#E6DDD0", "Cozy Dim Sepia (Evening)"), ("#FFFFFF", "Crisp White") };
        private readonly (string Hex, string Name)[] _nightCanvases = { ("#232220", "Matte Night Charcoal (Zero Halation)"), ("#121214", "Obsidian Studio"), ("#16191D", "Midnight Slate"), ("#141A16", "Deep Forest Night"), ("#181513", "Warm Espresso Dark") };

        public MainWindow()
        {
            InitializeComponent();
            _root = System.IO.Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AnydrawApex");
            Directory.CreateDirectory(_root); Directory.CreateDirectory(System.IO.Path.Combine(_root, "notebooks"));
            System.Text.Encoding.RegisterProvider(System.Text.CodePagesEncodingProvider.Instance);

            MainInkCanvas.Strokes.StrokesChanged += MainInkCanvas_StrokesChanged;
            
            MainInkCanvas.SelectionMoving += MainInkCanvas_SelectionTransforming; MainInkCanvas.SelectionMoved += MainInkCanvas_SelectionTransformed;
            MainInkCanvas.SelectionResizing += MainInkCanvas_SelectionTransforming; MainInkCanvas.SelectionResized += MainInkCanvas_SelectionTransformed;

            _laserHoldTimer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(0.8) }; _laserHoldTimer.Tick += LaserHold_Tick;
            _laserPerStrokeTimer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(55) }; _laserPerStrokeTimer.Tick += LaserPerStroke_Tick;
            _saveDebounce = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(900) }; _saveDebounce.Tick += (s, e) => { _saveDebounce.Stop(); PersistAll(); };
            _pdfQualityTimer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(220) }; _pdfQualityTimer.Tick += async (s, e) => { _pdfQualityTimer.Stop(); await ReRenderPdfQuality(); };
            _thumbRenderTimer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(2500) }; _thumbRenderTimer.Tick += (s, e) => { _thumbRenderTimer.Stop(); UpdateActiveThumbInPlace(); };
            _islandPulseTimer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(1400) }; _islandPulseTimer.Tick += (s, e) => { _islandPulseTimer.Stop(); IslandActivityPill.Visibility = Visibility.Collapsed; };

            LoadSettingsAndLibrary();
            _penColor = SafeColor(_settings.PenColor, SafeColor("#1D4473", Colors.Navy));
            _highlightColor = SafeColor(_settings.HighlightColor, SafeColor("#E8C56E", Colors.Yellow));
            _laserCoreColor = SafeColor(_settings.LaserCoreColor, Colors.White);
            _laserGlowColor = SafeColor(_settings.LaserGlowColor, SafeColor("#A33830", Colors.Red));
            _laserColor = _laserCoreColor;
            LaserInkCanvas.LaserRenderer.SetColors(_laserCoreColor, _laserGlowColor);
            _penSize = _settings.PenSize; _highlightSize = _settings.HighlightSize; _laserSize = _settings.LaserSize;
            MainInkCanvas.SmoothPlugin.SmoothingEnabled = _settings.LiveSmoothingEnabled;

            BuildPalettes(); ApplySettingsToUI(); ApplyUiTheme(_settings.UiThemeId); UpdateUndoRedoButtons();
            Loaded += (s, e) => { _appLoaded = true; UpdateDisplayMenuLabel(); ApplyUiTheme(_settings.UiThemeId); ShowLibrary(); };
        }

        [DllImport("wintab32.dll", EntryPoint = "WTInfoW")] private static extern uint WTInfo(uint category, uint index, IntPtr output);
        [DllImport("wintab32.dll", EntryPoint = "WTOpenW")] private static extern IntPtr WTOpen(IntPtr hwnd, IntPtr context, bool enable);
        [DllImport("wintab32.dll")] private static extern bool WTClose(IntPtr context);
        [DllImport("wintab32.dll")] private static extern bool WTOverlap(IntPtr context, bool toTop);
        private IntPtr _wintab;
        private int _wintabProximityMsg;
        private bool _wintabSeen, _wintabNear;
        private bool PenNear => _wintabSeen ? _wintabNear : _penInRange;

        [DllImport("wintab32.dll")] private static extern bool WTPacket(IntPtr context, uint serial, [Out] uint[] packet);
        private bool _wintabErase, _wintabTip, _wintabButton;
        private uint _wintabCursor = uint.MaxValue;
        private bool _wintabCursorIsEraser;

        private void OnWintabPacket(uint serial)
        {
            var packet = new uint[2]; // cursor, buttons
            if (!WTPacket(_wintab, serial, packet)) return;
            if (packet[0] != _wintabCursor) { _wintabCursor = packet[0]; _wintabCursorIsEraser = WintabCursorName(packet[0]).IndexOf("eraser", StringComparison.OrdinalIgnoreCase) >= 0; }
            bool tip = (packet[1] & 1) != 0, button = (packet[1] & ~1u) != 0;
            bool tipPressed = tip && !_wintabTip, buttonPressed = button && !_wintabButton;
            bool changed = tip != _wintabTip || button != _wintabButton;
            _wintabTip = tip; _wintabButton = button;
            if (_settings.PenSignalDiagnostic && changed) ShowIslandPulse($"Wintab cursor={packet[0]} buttons={packet[1]} eraserEnd={_wintabCursorIsEraser}", Colors.Gold);
            if (NotebookView.Visibility != Visibility.Visible) return;
            if (_settings.StylusTapToggleEraser) { if (buttonPressed) ToggleEraserTool(); SetWintabErase(_wintabCursorIsEraser); }
            else SetWintabErase(button || _wintabCursorIsEraser);
            if (_wintabErase && tipPressed && MainInkCanvas.IsMouseOver) EraseAtPoint(Mouse.GetPosition(MainInkCanvas));
        }

        private void SetWintabErase(bool on)
        {
            if (on == _wintabErase || (on && LaserBtn.IsChecked == true)) return;
            _wintabErase = on;
            if (on) EnterManualEraseMode("Wintab"); else ExitManualEraseMode();
        }

        private string WintabCursorName(uint cursor)
        {
            uint size = WTInfo(100 + cursor, 1, IntPtr.Zero);
            if (size == 0) return "";
            IntPtr buffer = Marshal.AllocHGlobal((int)size);
            try { WTInfo(100 + cursor, 1, buffer); return Marshal.PtrToStringUni(buffer) ?? ""; }
            finally { Marshal.FreeHGlobal(buffer); }
        }

        private void OpenWintab(IntPtr hwnd)
        {
            IntPtr buffer = IntPtr.Zero;
            try
            {
                uint size = WTInfo(4, 0, IntPtr.Zero); // default system context
                if (size == 0) return;
                buffer = Marshal.AllocHGlobal((int)size);
                WTInfo(4, 0, buffer);
                Marshal.WriteInt32(buffer, 80, Marshal.ReadInt32(buffer, 80) | 0x0001 | 0x0004); // keep cursor, send messages
                _wintabProximityMsg = Marshal.ReadInt32(buffer, 92) + 5; // WT_PROXIMITY
                Marshal.WriteInt32(buffer, 104, 0x0020 | 0x0040); // data: cursor, buttons
                Marshal.WriteInt32(buffer, 108, 0);               // absolute button state
                Marshal.WriteInt32(buffer, 112, 0x0020 | 0x0040 | 0x0080 | 0x0100); // report on change or movement
                Marshal.WriteInt32(buffer, 116, -1); Marshal.WriteInt32(buffer, 120, -1); // all buttons
                _wintab = WTOpen(hwnd, buffer, true);
                if (_wintab == IntPtr.Zero) return;
                Activated += (s, e) => { if (_wintab != IntPtr.Zero) WTOverlap(_wintab, true); };
                Closed += (s, e) => { if (_wintab != IntPtr.Zero) WTClose(_wintab); _wintab = IntPtr.Zero; };
            }
            catch (DllNotFoundException) { }
            catch (EntryPointNotFoundException) { }
            finally { if (buffer != IntPtr.Zero) Marshal.FreeHGlobal(buffer); }
        }

        private void OnWintabProximity(bool near)
        {
            _wintabSeen = true; _wintabNear = near; _lastLaserActivityUtc = DateTime.UtcNow;
            if (!near) { _wintabButton = false; _wintabTip = false; SetWintabErase(false); }
            if (_settings.PenSignalDiagnostic) ShowIslandPulse(near ? "Wintab: pen near" : "Wintab: pen left", Colors.Gold);
            if (_settings.LaserProximityMode != "HoldWhileInProximity") return;
            if (near) CancelLaserGroupFade(); else RestartLaserHoldTimer();
        }

        private void Window_SourceInitialized(object sender, EventArgs e)
        {
            var hwnd = new WindowInteropHelper(this).Handle;
            HwndSource.FromHwnd(hwnd)?.AddHook(WndProc);
            OpenWintab(hwnd);
        }

        // Disable Windows barrel-button circle / press-and-hold ring / flicks hijack at OS level
        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (_wintab != IntPtr.Zero && msg == _wintabProximityMsg - 5 && lParam == _wintab) OnWintabPacket((uint)wParam.ToInt64());
            if (_wintab != IntPtr.Zero && msg == _wintabProximityMsg && wParam == _wintab) OnWintabProximity((lParam.ToInt64() & 0xFFFF) != 0);
            if (msg == WM_TABLET_QUERYSYSTEMGESTURESTATUS) { handled = true; return new IntPtr(DISABLE_PEN_GESTURES); }
            return IntPtr.Zero;
        }

        private void GetCurrentMonitorMetrics(out double dipW, out double dipH, out int physW, out int physH, out double dpiScale)
        {
            try
            {
                var hwnd = new WindowInteropHelper(this).Handle;
                if (hwnd != IntPtr.Zero)
                {
                    IntPtr hMon = MonitorFromWindow(hwnd, 2); var mi = new MONITORINFOEX { cbSize = Marshal.SizeOf<MONITORINFOEX>() };
                    if (hMon != IntPtr.Zero && GetMonitorInfo(hMon, ref mi))
                    {
                        physW = Math.Max(320, mi.rcMonitor.Right - mi.rcMonitor.Left); physH = Math.Max(240, mi.rcMonitor.Bottom - mi.rcMonitor.Top);
                        var dpi = VisualTreeHelper.GetDpi(this); dpiScale = dpi.DpiScaleX > 0 ? dpi.DpiScaleX : 1.0; double sy = dpi.DpiScaleY > 0 ? dpi.DpiScaleY : dpiScale;
                        dipW = Math.Round(physW / dpiScale); dipH = Math.Round(physH / sy); return;
                    }
                }
            }
            catch { }
            dipW = SystemParameters.PrimaryScreenWidth > 0 ? SystemParameters.PrimaryScreenWidth : 1920; dipH = SystemParameters.PrimaryScreenHeight > 0 ? SystemParameters.PrimaryScreenHeight : 1080; dpiScale = 1.0; physW = (int)Math.Round(dipW); physH = (int)Math.Round(dipH);
        }

        private void UpdateDisplayMenuLabel() { if (DisplaySizeMenuBtn == null) return; GetCurrentMonitorMetrics(out _, out _, out int pw, out int ph, out double sc); DisplaySizeMenuBtn.Content = $"My Display ({pw}\u00D7{ph} @ {Math.Round(sc * 100)}%)"; }
        private void Window_DpiChanged(object sender, DpiChangedEventArgs e) { UpdateDisplayMenuLabel(); if (_activePage != null) { RefreshBounds(); UpdateGridBackground(); } }
        private void ApplyNativeWindowBackdrop(bool isDark) { try { var h = new WindowInteropHelper(this).Handle; if (h == IntPtr.Zero) return; int dv = isDark ? 1 : 0; DwmSetWindowAttribute(h, 20, ref dv, 4); int cp = 2; DwmSetWindowAttribute(h, 33, ref cp, 4); } catch { } }
        private Color ModAlpha(Color c, double pct) => Color.FromArgb((byte)Math.Clamp(c.A * (pct / 100.0), 40, 255), c.R, c.G, c.B);

        private void ApplyUiTheme(string themeId)
        {
            if (string.IsNullOrWhiteSpace(themeId)) themeId = "AppleLiquidGlass";
            _settings.UiThemeId = themeId;
            bool isDark = true;
            string winBg = "#09090D", chromeBg = "#CC111217", isl1 = "#E01C1E26", isl2 = "#C4101116", dock1 = "#D81B1D25", dock2 = "#BE101116", popBg = "#EC14151B";
            string rim1 = "#78FFFFFF", rim2 = "#28FFFFFF", rim3 = "#14FFFFFF", txt1 = "#F8FAFC", txt2 = "#94A3B8", accent = "#0A84FF", hover = "#26FFFFFF", inputBg = "#0B0C10", div = "#22FFFFFF";
            switch (themeId)
            {
                case "LiquidGlassLight": isDark = false; winBg = "#E3DFD8"; chromeBg = "#E2F6F4EF"; isl1 = "#EEFCFBF8"; isl2 = "#D8ECE8E0"; dock1 = "#EAFBF9F5"; dock2 = "#D4ECE7DF"; popBg = "#F5F7F4EE"; rim1 = "#FFFFFFFF"; rim2 = "#5094A3B8"; rim3 = "#26000000"; txt1 = "#1E293B"; txt2 = "#64748B"; accent = "#007AFF"; hover = "#18000000"; inputBg = "#EAE4DC"; div = "#22000000"; break;
                case "KyotoPaperMinimal": isDark = false; winBg = "#E5DDD3"; chromeBg = "#EDE5DC"; isl1 = "#F4EFE7"; isl2 = "#EFE8DE"; dock1 = "#F4EFE7"; dock2 = "#EDE5DC"; popBg = "#F7F2EB"; rim1 = "#D2C7BA"; rim2 = "#C7BBB0"; rim3 = "#BFB2A6"; txt1 = "#3B3530"; txt2 = "#786F66"; accent = "#B86B4B"; hover = "#143B3530"; inputBg = "#E8DFD4"; div = "#283B3530"; break;
                case "EInkMonochrome": isDark = false; winBg = "#DBD9D3"; chromeBg = "#E7E6E2"; isl1 = "#EFEEEA"; isl2 = "#E7E6E2"; dock1 = "#EFEEEA"; dock2 = "#E7E6E2"; popBg = "#F2F1ED"; rim1 = "#552E2F30"; rim2 = "#402E2F30"; rim3 = "#552E2F30"; txt1 = "#1F2022"; txt2 = "#5C5E61"; accent = "#2E2F30"; hover = "#14000000"; inputBg = "#DFDDD8"; div = "#302E2F30"; break;
                case "ObsidianProStudio": isDark = true; winBg = "#08080A"; chromeBg = "#111114"; isl1 = "#18191E"; isl2 = "#111216"; dock1 = "#18191E"; dock2 = "#111216"; popBg = "#15161B"; rim1 = "#36FFFFFF"; rim2 = "#1FFFFFFF"; rim3 = "#14FFFFFF"; txt1 = "#F8FAFC"; txt2 = "#94A3B8"; accent = "#38BDF8"; hover = "#24FFFFFF"; inputBg = "#0B0B0E"; div = "#22FFFFFF"; break;
            }
            Color ca = SafeColor(accent, Colors.DodgerBlue); if (!string.IsNullOrWhiteSpace(_settings.CustomAccentHex)) ca = SafeColor(_settings.CustomAccentHex, ca);
            double gPct = Math.Clamp(_settings.GlassOpacityPercent, 45, 100);
            Resources["ThemeWindowBg"] = new SolidColorBrush(SafeColor(winBg, Colors.Black));
            Resources["ThemeChromeBg"] = new SolidColorBrush(ModAlpha(SafeColor(chromeBg, Colors.Black), gPct));
            Resources["ThemeIslandBg"] = new LinearGradientBrush(ModAlpha(SafeColor(isl1, Colors.Black), gPct), ModAlpha(SafeColor(isl2, Colors.Black), gPct), 90);
            Resources["ThemeDockBg"] = new LinearGradientBrush(ModAlpha(SafeColor(dock1, Colors.Black), gPct), ModAlpha(SafeColor(dock2, Colors.Black), gPct), 90);
            Resources["ThemePopoverBg"] = new SolidColorBrush(SafeColor(popBg, Colors.Black));
            var rim = new LinearGradientBrush { StartPoint = new Point(0, 0), EndPoint = new Point(1, 1) }; rim.GradientStops.Add(new GradientStop(SafeColor(rim1, Colors.White), 0)); rim.GradientStops.Add(new GradientStop(SafeColor(rim2, Colors.Gray), 0.5)); rim.GradientStops.Add(new GradientStop(SafeColor(rim3, Colors.Gray), 1)); Resources["ThemeRimBrush"] = rim;
            Resources["ThemeTextPrimary"] = new SolidColorBrush(SafeColor(txt1, Colors.White)); Resources["ThemeTextMuted"] = new SolidColorBrush(SafeColor(txt2, Colors.Gray));
            Resources["ThemeAccentBrush"] = new SolidColorBrush(ca); Resources["ThemeActiveToolBg"] = new SolidColorBrush(Color.FromArgb(44, ca.R, ca.G, ca.B)); Resources["ThemeActiveToolBorder"] = new SolidColorBrush(Color.FromArgb(145, ca.R, ca.G, ca.B));
            Resources["ThemeHoverBg"] = new SolidColorBrush(SafeColor(hover, Colors.Gray)); Resources["ThemeInputBg"] = new SolidColorBrush(SafeColor(inputBg, Colors.Black)); Resources["ThemeDividerBrush"] = new SolidColorBrush(SafeColor(div, Colors.Gray));
            if (DynamicIslandBorder != null) DynamicIslandBorder.Visibility = _settings.DynamicIslandMode == "Hidden" ? Visibility.Collapsed : Visibility.Visible;
            ApplyNativeWindowBackdrop(isDark);
        }

        private void ShowIslandPulse(string message, Color dotColor)
        {
            if (DynamicIslandBorder == null || _settings.DynamicIslandMode == "Hidden") return;
            IslandActivityDot.Fill = new SolidColorBrush(dotColor); IslandActivityText.Text = message; IslandActivityPill.Visibility = Visibility.Visible;
            var ease = new BackEase { Amplitude = 0.25, EasingMode = EasingMode.EaseOut };
            IslandPulseScale.BeginAnimation(ScaleTransform.ScaleXProperty, new DoubleAnimation(0.90, 1.0, TimeSpan.FromMilliseconds(160)) { EasingFunction = ease });
            IslandPulseScale.BeginAnimation(ScaleTransform.ScaleYProperty, new DoubleAnimation(0.90, 1.0, TimeSpan.FromMilliseconds(160)) { EasingFunction = ease });
            _islandPulseTimer.Stop(); _islandPulseTimer.Start();
        }

        private void UpdateIslandTelemetry()
        {
            if (IslandSectionDot == null) return;
            if (_activeSection != null) IslandSectionDot.Fill = new SolidColorBrush(SafeColor(_activeSection.Color, Colors.DodgerBlue));
            if (ActiveColorIndicator != null && SizeSlider != null) { IslandToolDot.Fill = ActiveColorIndicator.Fill; string tn = PenBtn.IsChecked == true ? "Pen" : HighlightBtn.IsChecked == true ? "Highlighter" : LaserBtn.IsChecked == true ? "Laser" : EraserBtn.IsChecked == true ? "Eraser" : SelectBtn.IsChecked == true ? "Lasso" : "Pointer"; IslandToolText.Text = $"{tn} \u00B7 {SizeSlider.Value:F1}"; }
        }

        private void ThemePreset_Click(object sender, RoutedEventArgs e) { ApplyUiTheme(((Button)sender).Tag.ToString()); ScheduleSave(); ShowIslandPulse($"Theme: {((Button)sender).Content}", ((SolidColorBrush)Resources["ThemeAccentBrush"]).Color); }
        private void CycleUiTheme_Click(object sender, RoutedEventArgs e) { int idx = Array.IndexOf(_themeOrder, _settings.UiThemeId); string next = _themeOrder[(idx + 1) % _themeOrder.Length]; ApplyUiTheme(next); ScheduleSave(); ShowIslandPulse($"Theme: {next}", ((SolidColorBrush)Resources["ThemeAccentBrush"]).Color); }
        private void IslandMode_Click(object sender, RoutedEventArgs e) { _settings.DynamicIslandMode = ((Button)sender).Tag.ToString(); ApplyUiTheme(_settings.UiThemeId); ScheduleSave(); }

        private void ToggleZen_Click(object sender, RoutedEventArgs e) { MainToolbar.Visibility = MainToolbar.Visibility == Visibility.Visible ? Visibility.Collapsed : Visibility.Visible; }
        private void Header_MouseDown(object sender, MouseButtonEventArgs e) { if (e.ChangedButton == MouseButton.Left && e.ButtonState == MouseButtonState.Pressed) this.DragMove(); }
        private void Min_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; }
        private void Max_Click(object sender, RoutedEventArgs e) { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; }
        private void Close_Click(object sender, RoutedEventArgs e) { Close(); }
        private void Window_StateChanged(object sender, EventArgs e) { string p = WindowState == WindowState.Maximized ? "M 3 1 L 9 1 L 9 7 M 1 3 L 7 3 L 7 9 L 1 9 Z" : "M 1 1 L 9 1 L 9 9 L 1 9 Z"; if (NoteMaxIcon != null) NoteMaxIcon.Data = Geometry.Parse(p); if (LibMaxIcon != null) LibMaxIcon.Data = Geometry.Parse(p); }

        private Color SafeColor(string s, Color fb) { try { return (Color)ColorConverter.ConvertFromString(s); } catch { return fb; } }
        private bool IsColorLight(Color c) => (0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B) > 138.0;
        private string NotebookFolder(Notebook nb) { var f = System.IO.Path.Combine(_root, "notebooks", nb.Id); Directory.CreateDirectory(f); return f; }
        private string InkFile(Notebook nb, NotePage p) => System.IO.Path.Combine(NotebookFolder(nb), p.Id + ".isf");
        private void AtomicWriteText(string path, string content) { string tmp = path + ".tmp"; File.WriteAllText(tmp, content); File.Move(tmp, path, true); }
        private void CleanupOrphanedAsset(string fn) { if (string.IsNullOrEmpty(fn)) return; if (!_library.Notebooks.Any(nb => nb.Sections.Any(sec => sec.Pages.Any(pg => pg.PdfFileName == fn || pg.ImageFileName == fn)))) { string abs = System.IO.Path.Combine(_root, fn); _pdfCache.Remove(abs); try { if (File.Exists(abs)) File.Delete(abs); } catch { } } }

        private void LoadSettingsAndLibrary()
        {
            try { string sp = System.IO.Path.Combine(_root, "settings.json"); if (File.Exists(sp)) _settings = JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(sp)) ?? new AppSettings(); } catch { }
            // Migrate stale old settings so HoldWhileInProximity takes effect immediately
            if (_settings.SettingsSchemaVersion < 3) { _settings.LaserProximityMode = "HoldWhileInProximity"; _settings.SettingsSchemaVersion = 3; }
            try { string lp = System.IO.Path.Combine(_root, "library.json"); if (File.Exists(lp)) _library = JsonSerializer.Deserialize<Library>(File.ReadAllText(lp)) ?? new Library(); } catch { }
        }

        private void PersistAll() { try { AtomicWriteText(System.IO.Path.Combine(_root, "settings.json"), JsonSerializer.Serialize(_settings)); } catch { } try { AtomicWriteText(System.IO.Path.Combine(_root, "library.json"), JsonSerializer.Serialize(_library)); } catch { } SaveActivePageStrokes(); }
        private void SaveActivePageStrokes() { if (_activeNotebook == null || _activePage == null || MainInkCanvas == null) return; try { var f = InkFile(_activeNotebook, _activePage); if (MainInkCanvas.Strokes.Count == 0) { if (File.Exists(f)) File.Delete(f); return; } var t = f + ".tmp"; using (var fs = new FileStream(t, FileMode.Create, FileAccess.Write)) MainInkCanvas.Strokes.Save(fs); File.Move(t, f, true); } catch { } }
        private StrokeCollection LoadStrokes(Notebook nb, NotePage p) { try { var f = InkFile(nb, p); if (File.Exists(f)) using (var fs = new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.Read)) return new StrokeCollection(fs); } catch { } return new StrokeCollection(); }
        private void ScheduleSave() { _saveDebounce.Stop(); _saveDebounce.Start(); }
        private void TouchModified() { if (_activeNotebook != null) _activeNotebook.Modified = DateTime.Now; ScheduleSave(); if (_activePage != null) { _thumbCache.Remove(_activePage.Id); if (SidebarColumn != null && SidebarColumn.Width.Value > 0) { _thumbRenderTimer.Stop(); _thumbRenderTimer.Start(); } } }

        private void ApplySettingsToUI()
        {
            _isUpdatingUI = true;
            GlassOpacitySlider.Value = _settings.GlassOpacityPercent; CustomAccentHexInput.Text = _settings.CustomAccentHex ?? "";
            StylusTapToggle.IsChecked = _settings.StylusTapToggleEraser; PenDebugToggle.IsChecked = _settings.PenSignalDiagnostic; LiveSmoothToggle.IsChecked = _settings.LiveSmoothingEnabled;
            LightModeToggle.IsChecked = _settings.LightMode; AutoFitOnOpenToggle.IsChecked = _settings.AutoFitOnOpen; CursorDotRadio.IsChecked = _settings.CursorStyle == "Dot"; CursorRingRadio.IsChecked = _settings.CursorStyle == "Ring"; CursorCrossRadio.IsChecked = _settings.CursorStyle == "Cross"; CursorBrushRadio.IsChecked = _settings.CursorStyle == "Brush"; CursorArrowRadio.IsChecked = _settings.CursorStyle == "Arrow"; CursorSizeSlider.Value = _settings.CursorSize; CursorInkToggle.IsChecked = _settings.CursorUsesInk; CursorHexInput.Text = _settings.CursorHex;
            PressureToggle.IsChecked = _settings.PressureEnabled; StrokeEraserToggle.IsChecked = _settings.StrokeEraserEnabled; PenOnlyToggle.IsChecked = _settings.PenOnly;
            LaserProximityToggle.IsChecked = _settings.LaserProximityMode == "HoldWhileInProximity"; LaserPerStrokeToggle.IsChecked = _settings.LaserProximityMode == "PerStrokeIndependent"; LaserPermanentToggle.IsChecked = _settings.LaserPermanent; ScribbleEraseToggle.IsChecked = _settings.ScribbleEraseEnabled; AutoExpandToggle.IsChecked = _settings.AutoExpandInfinite;
            LaserCoreHexInput.Text = _settings.LaserCoreColor; LaserGlowHexInput.Text = _settings.LaserGlowColor; LaserHoldInput.Text = _settings.LaserHoldDelay.ToString("F1"); LaserFadeInput.Text = _settings.LaserFadeDuration.ToString("F1");
            CustomInkHex.Text = _settings.CustomInkHexStr; CustomBgHex.Text = _settings.CustomBgHexStr;
            QuickInk1Dot.Fill = new SolidColorBrush(SafeColor(_settings.QuickInk1, SafeColor("#1D4473", Colors.Navy))); QuickInk2Dot.Fill = new SolidColorBrush(SafeColor(_settings.QuickInk2, SafeColor("#A33830", Colors.Red))); QuickInk3Dot.Fill = new SolidColorBrush(SafeColor(_settings.QuickInk3, SafeColor("#3B3530", Colors.Black)));
            EnableInkOpacityToggle.IsChecked = _settings.EnableCustomOpacity; InkOpacitySlider.Value = _settings.CustomOpacityValue;
            if (_settings.ActiveTool == "Pointer") PointerBtn.IsChecked = true; else if (_settings.ActiveTool == "Select") SelectBtn.IsChecked = true; else if (_settings.ActiveTool == "Highlight") HighlightBtn.IsChecked = true; else if (_settings.ActiveTool == "Laser") LaserBtn.IsChecked = true; else if (_settings.ActiveTool == "Eraser") EraserBtn.IsChecked = true; else PenBtn.IsChecked = true;
            if (_activePage != null) GridGapInput.Text = _activePage.GridGap.ToString("F0");
            _isUpdatingUI = false;
        }

        private void Setting_Changed(object sender, RoutedEventArgs e)
        {
            if (!_appLoaded || _isUpdatingUI) return;
            bool oldLight = _settings.LightMode;
            _settings.GlassOpacityPercent = GlassOpacitySlider.Value; _settings.CustomAccentHex = CustomAccentHexInput.Text.Trim();
            _settings.StylusTapToggleEraser = StylusTapToggle.IsChecked == true; _settings.PenSignalDiagnostic = PenDebugToggle.IsChecked == true; _settings.LiveSmoothingEnabled = LiveSmoothToggle.IsChecked == true; MainInkCanvas.SmoothPlugin.SmoothingEnabled = _settings.LiveSmoothingEnabled;
            _settings.LightMode = LightModeToggle.IsChecked == true; _settings.AutoFitOnOpen = AutoFitOnOpenToggle.IsChecked == true; if (CursorDotRadio.IsChecked == true) _settings.CursorStyle = "Dot"; if (CursorRingRadio.IsChecked == true) _settings.CursorStyle = "Ring"; if (CursorCrossRadio.IsChecked == true) _settings.CursorStyle = "Cross"; if (CursorBrushRadio.IsChecked == true) _settings.CursorStyle = "Brush"; if (CursorArrowRadio.IsChecked == true) _settings.CursorStyle = "Arrow"; _settings.CursorSize = CursorSizeSlider.Value; _settings.CursorUsesInk = CursorInkToggle.IsChecked == true; _settings.CursorHex = CursorHexInput.Text.Trim();
            _settings.PressureEnabled = PressureToggle.IsChecked == true; _settings.StrokeEraserEnabled = StrokeEraserToggle.IsChecked == true; _settings.PenOnly = PenOnlyToggle.IsChecked == true;
            string mode = LaserProximityToggle.IsChecked == true ? "HoldWhileInProximity" : LaserPerStrokeToggle.IsChecked == true ? "PerStrokeIndependent" : "SmartFadeAfterLift"; if (mode != _settings.LaserProximityMode) { _settings.LaserProximityMode = mode; ClearLaserStrokes(); } _settings.LaserPermanent = LaserPermanentToggle.IsChecked == true; _settings.ScribbleEraseEnabled = ScribbleEraseToggle.IsChecked == true; _settings.AutoExpandInfinite = AutoExpandToggle.IsChecked == true;
            _settings.LaserCoreColor = LaserCoreHexInput.Text.Trim(); _settings.LaserGlowColor = LaserGlowHexInput.Text.Trim();
            _laserCoreColor = SafeColor(_settings.LaserCoreColor, Colors.White); _laserGlowColor = SafeColor(_settings.LaserGlowColor, SafeColor("#A33830", Colors.Red));
            LaserInkCanvas.LaserRenderer.SetColors(_laserCoreColor, _laserGlowColor);
            _settings.EnableCustomOpacity = EnableInkOpacityToggle.IsChecked == true; _settings.CustomOpacityValue = InkOpacitySlider.Value;
            if (double.TryParse(LaserHoldInput.Text, out double h)) _settings.LaserHoldDelay = Math.Max(0.1, h);
            if (double.TryParse(LaserFadeInput.Text, out double f)) _settings.LaserFadeDuration = Math.Max(0.1, f);
            if (_activePage != null && double.TryParse(GridGapInput.Text, out double gap) && gap >= 8 && gap <= 400) _activePage.GridGap = gap;
            if (oldLight != _settings.LightMode && _activePage != null && _activePage.Kind == "Blank") { _activePage.BgColor = _settings.LightMode ? "#EDE5DC" : "#232220"; if (PenBtn.IsChecked == true) SetInkColor(_settings.LightMode ? "#1D4473" : "#D6CFC5"); }
            ApplyUiTheme(_settings.UiThemeId); UpdateGridBackground(); ApplyPenAttributes(); ScheduleSave();
        }

        private void InkOpacityInput_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Enter) { CommitInkOpacityInput(); e.Handled = true; Workspace.Focus(); } }
        private void InkOpacityInput_LostFocus(object sender, RoutedEventArgs e) { CommitInkOpacityInput(); }
        private void CommitInkOpacityInput() { if (double.TryParse(InkOpacityInput.Text, out double v)) InkOpacitySlider.Value = Math.Clamp(v, 10, 100); else InkOpacityInput.Text = InkOpacitySlider.Value.ToString("F0"); }
        private void SizeInput_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Enter) { CommitSizeInput(); e.Handled = true; Workspace.Focus(); } }
        private void SizeInput_LostFocus(object sender, RoutedEventArgs e) { CommitSizeInput(); }
        private void CommitSizeInput() { if (double.TryParse(SizeInput.Text, out double v)) SizeSlider.Value = Math.Clamp(v, 0.5, 50); else SizeInput.Text = SizeSlider.Value.ToString("F1"); }

        private void BuildPalettes()
        {
            PaletteGrid.Children.Clear(); BgPaletteGrid.Children.Clear();
            foreach (var it in _proInks) { var b = new Border { Width = 27, Height = 27, Margin = new Thickness(4), CornerRadius = new CornerRadius(14), Background = new SolidColorBrush(SafeColor(it.Hex, Colors.White)), BorderBrush = new SolidColorBrush(Color.FromArgb(75, 255, 255, 255)), BorderThickness = new Thickness(1), Cursor = Cursors.Hand, ToolTip = $"{it.Name} ({it.Hex})" }; string h = it.Hex; b.MouseLeftButtonDown += (s, e) => { SetInkColor(h); ColorPopup.IsOpen = false; }; PaletteGrid.Children.Add(b); }
            foreach (var it in _paperCanvases.Concat(_nightCanvases)) { var b = new Border { Width = 34, Height = 26, Margin = new Thickness(4), CornerRadius = new CornerRadius(7), Background = new SolidColorBrush(SafeColor(it.Hex, Colors.Black)), BorderBrush = new SolidColorBrush(Color.FromArgb(100, 148, 163, 184)), BorderThickness = new Thickness(1), Cursor = Cursors.Hand, ToolTip = $"{it.Name} ({it.Hex})" }; string h = it.Hex; b.MouseLeftButtonDown += (s, e) => { SetCanvasColor(h); ColorPopup.IsOpen = false; }; BgPaletteGrid.Children.Add(b); }
        }

        private void QuickInk_Click(object sender, RoutedEventArgs e) { if (sender == QuickInk1) SetInkColor(_settings.QuickInk1); else if (sender == QuickInk2) SetInkColor(_settings.QuickInk2); else if (sender == QuickInk3) SetInkColor(_settings.QuickInk3); if (PointerBtn.IsChecked == true || EraserBtn.IsChecked == true || SelectBtn.IsChecked == true || LaserBtn.IsChecked == true) PenBtn.IsChecked = true; }
        private void QuickInk_RightClick(object sender, MouseButtonEventArgs e) { Color c = ((SolidColorBrush)ActiveColorIndicator.Fill).Color; string hex = string.Format("#{0:X2}{1:X2}{2:X2}", c.R, c.G, c.B); if (sender == QuickInk1) { _settings.QuickInk1 = hex; QuickInk1Dot.Fill = new SolidColorBrush(c); } else if (sender == QuickInk2) { _settings.QuickInk2 = hex; QuickInk2Dot.Fill = new SolidColorBrush(c); } else if (sender == QuickInk3) { _settings.QuickInk3 = hex; QuickInk3Dot.Fill = new SolidColorBrush(c); } ScheduleSave(); ShowIslandPulse($"Saved Quick Ink {hex}", c); e.Handled = true; }
        private void SetInkColor(string hex) { Color c = SafeColor(hex, Colors.White); ActiveColorIndicator.Fill = new SolidColorBrush(c); if (MainInkCanvas != null && MainInkCanvas.GetSelectedStrokes().Count > 0) { foreach (var s in MainInkCanvas.GetSelectedStrokes()) s.DrawingAttributes.Color = c; TouchModified(); } if (HighlightBtn.IsChecked == true) { _highlightColor = c; _settings.HighlightColor = hex; } else { _penColor = c; _settings.PenColor = hex; } ApplyPenAttributes(); UpdateIslandTelemetry(); ScheduleSave(); }
        private void SetCanvasColor(string hex) { if (_activePage != null) { _activePage.BgColor = hex; TouchModified(); } UpdateGridBackground(); ShowIslandPulse($"Canvas {hex}", SafeColor(hex, Colors.Beige)); }
        private void CustomInkHex_TextChanged(object sender, TextChangedEventArgs e) { if (!_appLoaded || _isUpdatingUI) return; string t = CustomInkHex.Text.Trim(); if (t.Length == 7 || t.Length == 9 || t.Length == 4) { try { var _ = (Color)ColorConverter.ConvertFromString(t); SetInkColor(t); _settings.CustomInkHexStr = t; ScheduleSave(); } catch { } } }
        private void CustomBgHex_TextChanged(object sender, TextChangedEventArgs e) { if (!_appLoaded || _isUpdatingUI) return; string t = CustomBgHex.Text.Trim(); if (t.Length == 7 || t.Length == 9 || t.Length == 4) { try { var _ = (Color)ColorConverter.ConvertFromString(t); SetCanvasColor(t); _settings.CustomBgHexStr = t; ScheduleSave(); } catch { } } }

        private void ShowLibrary() { SaveActivePageStrokes(); PersistAll(); _activeNotebook = null; _activeSection = null; _activePage = null; _thumbCache.Clear(); _thumbImages.Clear(); _pdfCache.Clear(); LibraryView.Opacity = 0; LibraryView.Visibility = Visibility.Visible; NotebookView.Visibility = Visibility.Collapsed; LibraryView.BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(200))); RenderLibrary(LibrarySearchBox.Text); }
        private void LibrarySearch_TextChanged(object sender, TextChangedEventArgs e) { SearchPlaceholder.Visibility = string.IsNullOrEmpty(LibrarySearchBox.Text) ? Visibility.Visible : Visibility.Collapsed; if (_appLoaded) RenderLibrary(LibrarySearchBox.Text); }
        private void RenderLibrary(string filter)
        {
            NotebookGrid.Children.Clear();
            var nb0 = new Border { Width = 200, Height = 260, CornerRadius = new CornerRadius(18), Margin = new Thickness(16), BorderBrush = (Brush)Resources["ThemeRimBrush"], BorderThickness = new Thickness(1.2), Background = (Brush)Resources["ThemeDockBg"], Cursor = Cursors.Hand };
            var sp = new StackPanel { HorizontalAlignment = HorizontalAlignment.Center, VerticalAlignment = VerticalAlignment.Center }; sp.Children.Add(new TextBlock { Text = "+", FontSize = 48, FontWeight = FontWeights.Light, Foreground = (Brush)Resources["ThemeAccentBrush"], HorizontalAlignment = HorizontalAlignment.Center }); sp.Children.Add(new TextBlock { Text = "New Workspace", Foreground = (Brush)Resources["ThemeTextPrimary"], Margin = new Thickness(0, 10, 0, 0), FontWeight = FontWeights.SemiBold, FontSize = 14 });
            nb0.Child = sp; nb0.MouseLeftButtonUp += (s, e) => NewNotebook(); NotebookGrid.Children.Add(nb0);
            foreach (var nb in _library.Notebooks.OrderByDescending(n => n.Modified))
            {
                if (!string.IsNullOrWhiteSpace(filter) && !(nb.Title ?? "").ToLower().Contains(filter.ToLower())) continue;
                var cv = new Border { Width = 200, Height = 260, CornerRadius = new CornerRadius(18), Margin = new Thickness(16), Background = new SolidColorBrush(SafeColor(nb.CoverColor, Colors.Navy)), Cursor = Cursors.Hand };
                var g = new Grid(); g.Children.Add(new Border { Width = 16, HorizontalAlignment = HorizontalAlignment.Left, Background = new SolidColorBrush(Color.FromArgb(60, 0, 0, 0)), CornerRadius = new CornerRadius(18, 0, 0, 18) });
                var st = new StackPanel { VerticalAlignment = VerticalAlignment.Bottom, Margin = new Thickness(24, 16, 16, 20) }; st.Children.Add(new TextBlock { Text = nb.Title, Foreground = Brushes.White, FontWeight = FontWeights.Bold, FontSize = 16, TextWrapping = TextWrapping.Wrap }); st.Children.Add(new TextBlock { Text = $"{nb.Sections.Count} sections \u00B7 {nb.Sections.Sum(x => x.Pages.Count)} pages", Foreground = new SolidColorBrush(Color.FromArgb(200, 255, 255, 255)), FontSize = 12, Margin = new Thickness(0, 6, 0, 0) }); g.Children.Add(st);
                var d = new Button { Style = (Style)FindResource("IconButton"), Width = 30, Height = 30, HorizontalAlignment = HorizontalAlignment.Right, VerticalAlignment = VerticalAlignment.Top, Margin = new Thickness(8), ToolTip = "Delete Workspace" }; d.Content = new System.Windows.Shapes.Path { Data = Geometry.Parse("M 0 0 L 12 12 M 12 0 L 0 12"), Stroke = new SolidColorBrush(Color.FromArgb(190, 255, 255, 255)), StrokeThickness = 2, Stretch = Stretch.Uniform, Width = 10, Height = 10 }; d.Click += (s, e) => { e.Handled = true; DeleteNotebook(nb); }; g.Children.Add(d);
                cv.Child = g; cv.MouseLeftButtonUp += (s, e) => { if (!e.Handled) OpenNotebook(nb); }; NotebookGrid.Children.Add(cv);
            }
        }

        private void NewNotebook() { var nb = new Notebook { Title = "Workspace " + (_library.Notebooks.Count + 1), CoverColor = _covers[_rng.Next(_covers.Length)] }; var s = new Section { Title = "Section 1" }; s.Pages.Add(new NotePage { BgColor = _settings.LightMode ? "#EDE5DC" : "#232220", GridPattern = 1, PageSizePreset = 6 }); nb.Sections.Add(s); _library.Notebooks.Add(nb); PersistAll(); OpenNotebook(nb); }
        private void DeleteNotebook(Notebook nb) { if (MessageBox.Show("Delete workspace \"" + nb.Title + "\" permanently?", "Delete", MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return; var a = nb.Sections.SelectMany(s => s.Pages).SelectMany(p => new[] { p.PdfFileName, p.ImageFileName }).Where(f => !string.IsNullOrEmpty(f)).Distinct().ToList(); _library.Notebooks.Remove(nb); try { Directory.Delete(NotebookFolder(nb), true); } catch { } foreach (var x in a) CleanupOrphanedAsset(x); PersistAll(); RenderLibrary(LibrarySearchBox.Text); }
        private void OpenNotebook(Notebook nb) { _activeNotebook = nb; if (nb.Sections.Count == 0) AddSectionTo(nb); _activeSection = nb.Sections[0]; NotebookView.Opacity = 0; LibraryView.Visibility = Visibility.Collapsed; NotebookView.Visibility = Visibility.Visible; NotebookView.BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(200))); NotebookTitleText.Text = nb.Title; UpdateDisplayMenuLabel(); RenderSections(); if (_activeSection.Pages.Count == 0) AddPageTo(_activeSection); SwitchPage(_activeSection.Pages[0]); }
        private void BackToLibrary_Click(object sender, RoutedEventArgs e) { ShowLibrary(); }
        private void NotebookTitle_Click(object sender, MouseButtonEventArgs e) { if (_activeNotebook != null) ShowRename("Rename Workspace", _activeNotebook.Title, t => { _activeNotebook.Title = string.IsNullOrWhiteSpace(t) ? _activeNotebook.Title : t.Trim(); NotebookTitleText.Text = _activeNotebook.Title; TouchModified(); }); }

        private void RenderSections()
        {
            SectionTabsPanel.Children.Clear();
            foreach (var sec in _activeNotebook.Sections)
            {
                var b = new Border { CornerRadius = new CornerRadius(10, 10, 0, 0), Padding = new Thickness(12, 6, 12, 6), Margin = new Thickness(0, 0, 4, 0), Cursor = Cursors.Hand, Background = sec == _activeSection ? (Brush)Resources["ThemeHoverBg"] : Brushes.Transparent };
                var sp = new StackPanel { Orientation = Orientation.Horizontal }; sp.Children.Add(new System.Windows.Shapes.Ellipse { Width = 8, Height = 8, Fill = new SolidColorBrush(SafeColor(sec.Color, Colors.SkyBlue)), Margin = new Thickness(0, 0, 7, 0), VerticalAlignment = VerticalAlignment.Center });
                sp.Children.Add(new TextBlock { Text = sec.Title, Foreground = sec == _activeSection ? (Brush)Resources["ThemeTextPrimary"] : (Brush)Resources["ThemeTextMuted"], FontWeight = FontWeights.SemiBold, FontSize = 12.5, VerticalAlignment = VerticalAlignment.Center });
                if (_activeNotebook.Sections.Count > 1) { var c = new Button { Style = (Style)FindResource("IconButton"), Margin = new Thickness(9, 0, 0, 0) }; c.Content = new System.Windows.Shapes.Path { Data = Geometry.Parse("M 0 0 L 8 8 M 8 0 L 0 8"), Stroke = (Brush)Resources["ThemeTextMuted"], StrokeThickness = 1.5, Stretch = Stretch.Uniform, Width = 7, Height = 7 }; var t = sec; c.Click += (s, e) => { e.Handled = true; DeleteSection(t); }; sp.Children.Add(c); }
                b.Child = sp; var st = sec; b.MouseLeftButtonUp += (s, e) => { if (!e.Handled) SwitchSection(st); };
                b.MouseRightButtonUp += (s, e) => { e.Handled = true; ShowRename("Rename Section", st.Title, x => { st.Title = string.IsNullOrWhiteSpace(x) ? st.Title : x.Trim(); TouchModified(); RenderSections(); UpdateIslandTelemetry(); }); };
                b.MouseLeftButtonDown += (s, e) => { if (e.ClickCount == 2) { e.Handled = true; ShowRename("Rename Section", st.Title, x => { st.Title = string.IsNullOrWhiteSpace(x) ? st.Title : x.Trim(); TouchModified(); RenderSections(); UpdateIslandTelemetry(); }); } };
                SectionTabsPanel.Children.Add(b);
            }
        }
        private Section AddSectionTo(Notebook nb) { var s = new Section { Title = "Section " + (nb.Sections.Count + 1), Color = _covers[_rng.Next(_covers.Length)] }; s.Pages.Add(new NotePage { BgColor = _settings.LightMode ? "#EDE5DC" : "#232220", GridPattern = 1, PageSizePreset = 6 }); nb.Sections.Add(s); return s; }
        private void ToggleSidebar_Click(object sender, RoutedEventArgs e) { SidebarColumn.Width = SidebarColumn.Width.Value > 0 ? new GridLength(0) : new GridLength(210); UpdateLayout(); UpdateCanvasCentering(); if (SidebarColumn.Width.Value > 0) RenderThumbs(); }
        private void AddSection_Click(object sender, RoutedEventArgs e) { var s = AddSectionTo(_activeNotebook); TouchModified(); RenderSections(); SwitchSection(s); }
        private void DeleteSection(Section sec) { if (_activeNotebook.Sections.Count <= 1 || MessageBox.Show("Delete section \"" + sec.Title + "\"?", "Delete", MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return; var a = sec.Pages.SelectMany(p => new[] { p.PdfFileName, p.ImageFileName }).Where(f => !string.IsNullOrEmpty(f)).Distinct().ToList(); foreach (var p in sec.Pages) { _thumbCache.Remove(p.Id); try { var f = InkFile(_activeNotebook, p); if (File.Exists(f)) File.Delete(f); } catch { } } int idx = _activeNotebook.Sections.IndexOf(sec); _activeNotebook.Sections.Remove(sec); foreach (var x in a) CleanupOrphanedAsset(x); TouchModified(); RenderSections(); SwitchSection(_activeNotebook.Sections[Math.Max(0, idx - 1)]); }
        private void SwitchSection(Section sec) { SaveActivePageStrokes(); _activeSection = sec; RenderSections(); if (sec.Pages.Count == 0) AddPageTo(sec); SwitchPage(sec.Pages[0]); }

        private NotePage AddPageTo(Section sec, int i = -1) { var p = new NotePage { Kind = "Blank" }; if (_activePage != null) { p.BgColor = _activePage.BgColor; p.GridPattern = _activePage.GridPattern; p.PageSizePreset = _activePage.PageSizePreset; p.GridGap = _activePage.GridGap; p.CustomPageWidth = _activePage.CustomPageWidth; p.CustomPageHeight = _activePage.CustomPageHeight; } else p.BgColor = _settings.LightMode ? "#EDE5DC" : "#232220"; if (i >= 0 && i <= sec.Pages.Count) sec.Pages.Insert(i, p); else sec.Pages.Add(p); return p; }
        private void UpdateActiveThumbInPlace() { if (_activePage != null && SidebarColumn.Width.Value > 0 && _thumbImages.TryGetValue(_activePage.Id, out var img)) EnsureThumb(_activePage, img); }
        private void RenderThumbs()
        {
            PageThumbPanel.Children.Clear(); _thumbImages.Clear(); if (_activeSection == null || SidebarColumn.Width.Value <= 0) return;
            int actIdx = _activePage != null ? Math.Max(0, _activeSection.Pages.IndexOf(_activePage)) : 0; var def = new List<(NotePage, Image, int)>();
            for (int i = 0; i < _activeSection.Pages.Count; i++)
            {
                var pg = _activeSection.Pages[i]; bool act = pg == _activePage;
                var cd = new Border { Margin = new Thickness(0, 0, 0, 12), CornerRadius = new CornerRadius(12), BorderThickness = new Thickness(act ? 2 : 1), BorderBrush = act ? (Brush)Resources["ThemeAccentBrush"] : (Brush)Resources["ThemeDividerBrush"], Background = act ? (Brush)Resources["ThemeActiveToolBg"] : Brushes.Transparent, Cursor = Cursors.Hand };
                var g = new Grid(); var pv = new Border { Height = 104, CornerRadius = new CornerRadius(8), Margin = new Thickness(8, 8, 8, 28), Background = new SolidColorBrush(SafeColor(pg.BgColor, Colors.Black)), ClipToBounds = true };
                var img = new Image { Stretch = Stretch.Uniform, VerticalAlignment = VerticalAlignment.Center, HorizontalAlignment = HorizontalAlignment.Center }; pv.Child = img; _thumbImages[pg.Id] = img; def.Add((pg, img, Math.Abs(i - actIdx)));
                g.Children.Add(pv); g.Children.Add(new TextBlock { Text = "Page " + (i + 1), Foreground = act ? (Brush)Resources["ThemeTextPrimary"] : (Brush)Resources["ThemeTextMuted"], FontSize = 11, FontWeight = act ? FontWeights.Bold : FontWeights.Medium, HorizontalAlignment = HorizontalAlignment.Center, VerticalAlignment = VerticalAlignment.Bottom, Margin = new Thickness(0, 0, 0, 7) });
                if (_activeSection.Pages.Count > 1) { var db = new Button { Style = (Style)FindResource("IconButton"), Width = 22, Height = 22, HorizontalAlignment = HorizontalAlignment.Right, VerticalAlignment = VerticalAlignment.Top, Margin = new Thickness(10) }; db.Content = new System.Windows.Shapes.Path { Data = Geometry.Parse("M 0 0 L 10 10 M 10 0 L 0 10"), Stroke = new SolidColorBrush(Color.FromRgb(244, 63, 94)), StrokeThickness = 2, Stretch = Stretch.Uniform, Width = 8, Height = 8 }; var cap = pg; db.Click += (s, e) => { e.Handled = true; DeletePageSafe(cap); }; g.Children.Add(db); }
                var ctx = new ContextMenu(); var tp = pg; var m1 = new MenuItem { Header = "Insert Blank Page After" }; m1.Click += (s, e) => { var np = AddPageTo(_activeSection, _activeSection.Pages.IndexOf(tp) + 1); TouchModified(); RenderThumbs(); SwitchPage(np); }; var m2 = new MenuItem { Header = "Duplicate Page" }; m2.Click += (s, e) => DuplicatePage(tp); var m3 = new MenuItem { Header = "Delete Page" }; m3.Click += (s, e) => DeletePageSafe(tp); ctx.Items.Add(m1); ctx.Items.Add(m2); ctx.Items.Add(new Separator()); ctx.Items.Add(m3); cd.ContextMenu = ctx;
                cd.Child = g; cd.PreviewMouseLeftButtonDown += (s, e) => { _dragStartPoint = e.GetPosition(null); };
                cd.MouseMove += (s, e) => { if (e.LeftButton == MouseButtonState.Pressed) { var cur = e.GetPosition(null); if (Math.Abs(cur.X - _dragStartPoint.X) > SystemParameters.MinimumHorizontalDragDistance || Math.Abs(cur.Y - _dragStartPoint.Y) > SystemParameters.MinimumVerticalDragDistance) DragDrop.DoDragDrop(cd, tp, DragDropEffects.Move); } };
                cd.AllowDrop = true; cd.DragOver += (s, e) => { if (e.Data.GetDataPresent(typeof(NotePage))) { e.Effects = DragDropEffects.Move; e.Handled = true; } };
                cd.Drop += (s, e) => { if (e.Data.GetData(typeof(NotePage)) is NotePage dp && dp != tp) { int o = _activeSection.Pages.IndexOf(dp), n = _activeSection.Pages.IndexOf(tp); if (o >= 0 && n >= 0) { _activeSection.Pages.RemoveAt(o); _activeSection.Pages.Insert(n, dp); TouchModified(); RenderThumbs(); UpdatePageUI(); } } };
                cd.MouseLeftButtonUp += (s, e) => { if (!e.Handled) SwitchPage(tp); }; PageThumbPanel.Children.Add(cd);
            }
            foreach (var x in def.OrderBy(d => d.Item3)) EnsureThumb(x.Item1, x.Item2);
        }

        private void DuplicatePage(NotePage src) { if (src == null || _activeSection == null) return; SaveActivePageStrokes(); var cl = new NotePage { Kind = src.Kind, PdfFileName = src.PdfFileName, PdfPageIndex = src.PdfPageIndex, PdfWidth = src.PdfWidth, PdfHeight = src.PdfHeight, ImageFileName = src.ImageFileName, ImageWidth = src.ImageWidth, ImageHeight = src.ImageHeight, BgColor = src.BgColor, GridPattern = src.GridPattern, GridGap = src.GridGap, PageSizePreset = src.PageSizePreset, CustomPageWidth = src.CustomPageWidth, CustomPageHeight = src.CustomPageHeight }; try { string si = InkFile(_activeNotebook, src); if (File.Exists(si)) File.Copy(si, InkFile(_activeNotebook, cl), true); } catch { } _activeSection.Pages.Insert(_activeSection.Pages.IndexOf(src) + 1, cl); TouchModified(); RenderThumbs(); SwitchPage(cl); }
        private async void EnsureThumb(NotePage p, Image img)
        {
            if (_thumbCache.TryGetValue(p.Id, out var c)) { img.Source = c; return; }
            await _thumbGate.WaitAsync();
            try
            {
                if (_activeNotebook == null || _activeSection == null || !_activeSection.Pages.Contains(p)) return;
                if (_thumbCache.TryGetValue(p.Id, out c)) { img.Source = c; return; }
                GetPageDimensions(p.PageSizePreset, out double w, out double h); if (p.CustomPageWidth > 0) w = p.CustomPageWidth; if (p.CustomPageHeight > 0) h = p.CustomPageHeight; if (p.Kind == "Pdf" && p.PdfWidth > 0) { w = p.PdfWidth; h = p.PdfHeight; } if (p.Kind == "Image" && p.ImageWidth > 0) { w = p.ImageWidth; h = p.ImageHeight; }
                BitmapSource pb = null; BitmapImage ib = null;
                if (p.Kind == "Pdf" && !string.IsNullOrEmpty(p.PdfFileName)) { try { pb = await RenderPdf(await GetPdfDoc(System.IO.Path.Combine(_root, p.PdfFileName)), (uint)p.PdfPageIndex, w, h, 0.25); } catch { } }
                else if (p.Kind == "Image" && !string.IsNullOrEmpty(p.ImageFileName)) { try { ib = new BitmapImage(); ib.BeginInit(); ib.CacheOption = BitmapCacheOption.OnLoad; ib.UriSource = new Uri(System.IO.Path.Combine(_root, p.ImageFileName)); ib.DecodePixelWidth = 280; ib.EndInit(); ib.Freeze(); } catch { } }
                var vis = new DrawingVisual(); using (var dc = vis.RenderOpen()) { dc.DrawRectangle(new SolidColorBrush(SafeColor(p.BgColor, Colors.White)), null, new Rect(0, 0, w, h)); if (pb != null) dc.DrawImage(pb, new Rect(0, 0, w, h)); else if (ib != null) dc.DrawImage(ib, new Rect(0, 0, w, h)); var st = (p == _activePage && MainInkCanvas != null) ? MainInkCanvas.Strokes : LoadStrokes(_activeNotebook, p); if (st != null) foreach (Stroke s in st) s.Draw(dc); }
                double sc = 170.0 / Math.Max(w, h); var rtb = new RenderTargetBitmap(Math.Max(1, (int)(w * sc)), Math.Max(1, (int)(h * sc)), 96, 96, PixelFormats.Pbgra32);
                var sv = new DrawingVisual(); using (var dc = sv.RenderOpen()) { dc.PushTransform(new ScaleTransform(sc, sc)); dc.DrawDrawing(vis.Drawing); dc.Pop(); }
                rtb.Render(sv); rtb.Freeze(); _thumbCache[p.Id] = rtb; img.Source = rtb;
            }
            catch { }
            finally { _thumbGate.Release(); }
        }

        private void AddPage_Click(object sender, RoutedEventArgs e) { IslandExpandToggle.IsChecked = false; var p = AddPageTo(_activeSection, _activePage != null ? _activeSection.Pages.IndexOf(_activePage) + 1 : _activeSection.Pages.Count); TouchModified(); RenderThumbs(); SwitchPage(p); }
        private void DeletePageSafe(NotePage page) { if (_activeSection == null || _activeSection.Pages.Count <= 1 || page == null) return; bool hi = (page == _activePage) ? MainInkCanvas.Strokes.Count > 0 : File.Exists(InkFile(_activeNotebook, page)); if (hi && MessageBox.Show("This page contains ink. Delete it?", "Delete Page", MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return; int idx = _activeSection.Pages.IndexOf(page); try { var f = InkFile(_activeNotebook, page); if (File.Exists(f)) File.Delete(f); } catch { } _thumbCache.Remove(page.Id); string op = page.PdfFileName, oi = page.ImageFileName; bool wa = page == _activePage; if (wa) { _isUpdatingUI = true; MainInkCanvas.Strokes.Clear(); _isUpdatingUI = false; _activePage = null; } _activeSection.Pages.Remove(page); CleanupOrphanedAsset(op); CleanupOrphanedAsset(oi); TouchModified(); RenderThumbs(); if (wa) SwitchPage(_activeSection.Pages[Math.Max(0, idx - 1)]); else UpdatePageUI(); }

        private async void SwitchPage(NotePage page)
        {
            if (page == null) return; long tk = ++_pageSwitchToken;
            SaveActivePageStrokes(); _activePage = page; _undo.Clear(); _redo.Clear(); UpdateUndoRedoButtons();
            _isUpdatingUI = true; MainInkCanvas.Strokes.Clear(); ClearLaserStrokes(); _gridPattern = page.GridPattern; GridGapInput.Text = page.GridGap.ToString("F0"); _isUpdatingUI = false;
            UpdatePageUI(); Workspace.Opacity = 0; await RenderPageContent(); if (tk != _pageSwitchToken) return;
            _isUpdatingUI = true; MainInkCanvas.Strokes.Clear(); MainInkCanvas.Strokes.Add(LoadStrokes(_activeNotebook, page)); MainInkCanvas.Visibility = Visibility.Visible; _isUpdatingUI = false;
            RefreshBounds(); UpdateGridBackground(); RenderThumbs(); SyncToolToUI(); MainScroll.UpdateLayout();
            if (_settings.AutoFitOnOpen) _zoom = FitScale();
            ZoomTransform.ScaleX = _zoom; ZoomTransform.ScaleY = _zoom; UpdateZoomUI(); UpdateIslandTelemetry(); MainScroll.ScrollToHorizontalOffset(0); MainScroll.ScrollToVerticalOffset(0); UpdateCanvasCentering();
            Workspace.BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(160)));
        }

        private void UpdatePageUI() { if (_activeSection == null || _activePage == null || PageNumberInput == null) return; _isUpdatingUI = true; PageNumberInput.Text = (_activeSection.Pages.IndexOf(_activePage) + 1).ToString(); TotalPagesText.Text = "/ " + _activeSection.Pages.Count; _isUpdatingUI = false; UpdateIslandTelemetry(); }
        private void PageNumberInput_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Enter) { CommitPageJumpInput(); e.Handled = true; Workspace.Focus(); } }
        private void PageNumberInput_LostFocus(object sender, RoutedEventArgs e) { CommitPageJumpInput(); }
        private void CommitPageJumpInput() { if (_activeSection == null || _isUpdatingUI) return; if (int.TryParse(PageNumberInput.Text, out int n) && n >= 1 && n <= _activeSection.Pages.Count) SwitchPage(_activeSection.Pages[n - 1]); else UpdatePageUI(); }
        private void ShiftActivePageSelection(int off) { if (_activeSection == null || _activePage == null) return; int t = _activeSection.Pages.IndexOf(_activePage) + off; if (t >= 0 && t < _activeSection.Pages.Count) SwitchPage(_activeSection.Pages[t]); }
        private void PrevPage_Click(object sender, RoutedEventArgs e) { ShiftActivePageSelection(-1); }
        private void NextPage_Click(object sender, RoutedEventArgs e) { if (_activeSection == null || _activePage == null) return; int i = _activeSection.Pages.IndexOf(_activePage); if (i < _activeSection.Pages.Count - 1) SwitchPage(_activeSection.Pages[i + 1]); else { var p = AddPageTo(_activeSection); TouchModified(); RenderThumbs(); SwitchPage(p); } }

        private async System.Threading.Tasks.Task<Windows.Data.Pdf.PdfDocument> GetPdfDoc(string p) { if (_pdfCache.TryGetValue(p, out var d)) return d; var doc = await Windows.Data.Pdf.PdfDocument.LoadFromFileAsync(await StorageFile.GetFileFromPathAsync(p)); _pdfCache[p] = doc; return doc; }
        private async System.Threading.Tasks.Task<BitmapImage> RenderPdf(Windows.Data.Pdf.PdfDocument doc, uint idx, double w, double h, double sc) { using var pg = doc.GetPage(idx); using var st = new InMemoryRandomAccessStream(); await pg.RenderToStreamAsync(st, new Windows.Data.Pdf.PdfPageRenderOptions { DestinationWidth = (uint)Math.Max(1, w * sc), DestinationHeight = (uint)Math.Max(1, h * sc) }); using var rd = new DataReader(st.GetInputStreamAt(0)); await rd.LoadAsync((uint)st.Size); byte[] bt = new byte[st.Size]; rd.ReadBytes(bt); var bmp = new BitmapImage(); using var ms = new MemoryStream(bt); bmp.BeginInit(); bmp.CacheOption = BitmapCacheOption.OnLoad; bmp.StreamSource = ms; bmp.EndInit(); bmp.Freeze(); return bmp; }
        private async System.Threading.Tasks.Task RenderPageContent() { var pg = _activePage; if (pg.Kind == "Pdf" && !string.IsNullOrEmpty(pg.PdfFileName)) { BgImage.Source = null; BgImage.Visibility = Visibility.Collapsed; try { var d = await GetPdfDoc(System.IO.Path.Combine(_root, pg.PdfFileName)); _pdfDisplayW = pg.PdfWidth > 0 ? pg.PdfWidth : 800; _pdfDisplayH = pg.PdfHeight > 0 ? pg.PdfHeight : 1100; PdfImage.Source = await RenderPdf(d, (uint)pg.PdfPageIndex, _pdfDisplayW, _pdfDisplayH, Math.Min(8.0, Math.Max(2.0, _zoom * 2.5))); PdfImage.Visibility = Visibility.Visible; PageHost.Background = Brushes.White; } catch { PdfImage.Visibility = Visibility.Collapsed; } } else if (pg.Kind == "Image" && !string.IsNullOrEmpty(pg.ImageFileName)) { PdfImage.Source = null; PdfImage.Visibility = Visibility.Collapsed; try { var b = new BitmapImage(); using var fs = new FileStream(System.IO.Path.Combine(_root, pg.ImageFileName), FileMode.Open, FileAccess.Read, FileShare.Read); b.BeginInit(); b.CacheOption = BitmapCacheOption.OnLoad; b.StreamSource = fs; b.EndInit(); b.Freeze(); BgImage.Source = b; BgImage.Visibility = Visibility.Visible; PageHost.Background = Brushes.Transparent; } catch { BgImage.Visibility = Visibility.Collapsed; } } else { PdfImage.Source = null; PdfImage.Visibility = Visibility.Collapsed; BgImage.Source = null; BgImage.Visibility = Visibility.Collapsed; } }
        private async System.Threading.Tasks.Task ReRenderPdfQuality() { if (_activePage != null && _activePage.Kind == "Pdf" && PdfImage.Visibility == Visibility.Visible) { try { var d = await GetPdfDoc(System.IO.Path.Combine(_root, _activePage.PdfFileName)); PdfImage.Source = await RenderPdf(d, (uint)_activePage.PdfPageIndex, _pdfDisplayW, _pdfDisplayH, Math.Min(8.0, Math.Max(2.0, _zoom * 2.5))); } catch { } } }

        private void GetPageDimensions(int preset, out double w, out double h) { switch (preset) { case 1: w = 794; h = 1123; break; case 2: w = 1123; h = 794; break; case 3: w = 816; h = 1056; break; case 4: w = 1056; h = 816; break; case 5: w = 816; h = 1344; break; case 6: GetCurrentMonitorMetrics(out w, out h, out _, out _, out _); break; case 7: w = 3840; h = 2160; break; case 8: w = 1668; h = 2388; break; case 9: w = 1200; h = 1200; break; case 10: if (MainScroll != null && MainScroll.ViewportWidth > 120 && MainScroll.ViewportHeight > 120) { w = Math.Floor(MainScroll.ViewportWidth - 40); h = Math.Floor(MainScroll.ViewportHeight - 40); } else GetCurrentMonitorMetrics(out w, out h, out _, out _, out _); break; default: w = 2400; h = 1600; break; } }
        private void PageSize_Click(object sender, RoutedEventArgs e) { if (_activePage == null || _activePage.Kind != "Blank") { MessageBox.Show("Page sizes apply to Blank canvases only."); return; } if (int.TryParse(((Button)sender).Tag.ToString(), out int p)) { _activePage.PageSizePreset = p; _activePage.CustomPageWidth = 0; _activePage.CustomPageHeight = 0; RefreshBounds(); UpdateGridBackground(); TouchModified(); if (p == 10) PerformZoom(1.0 - _zoom); else if (_settings.AutoFitOnOpen) FitZoom_Click(null, null); } CanvasMenuToggle.IsChecked = false; IslandExpandToggle.IsChecked = false; }
        private void GridPattern_Click(object sender, RoutedEventArgs e) { if (_activePage == null || _activePage.Kind != "Blank") return; if (int.TryParse(((Button)sender).Tag.ToString(), out int p)) { _activePage.GridPattern = p; _gridPattern = p; UpdateGridBackground(); TouchModified(); } CanvasMenuToggle.IsChecked = false; }
        private void RefreshBounds() { if (_activePage == null) return; double w = 1920, h = 1080; if (_activePage.Kind == "Pdf" && PdfImage.Visibility == Visibility.Visible) { w = _pdfDisplayW; h = _pdfDisplayH; } else if (_activePage.Kind == "Image" && BgImage.Visibility == Visibility.Visible) { w = _activePage.ImageWidth > 0 ? _activePage.ImageWidth : 1920; h = _activePage.ImageHeight > 0 ? _activePage.ImageHeight : 1080; } else { GetPageDimensions(_activePage.PageSizePreset, out w, out h); if (_activePage.CustomPageWidth > 0) w = _activePage.CustomPageWidth; if (_activePage.CustomPageHeight > 0) h = _activePage.CustomPageHeight; } CornerResizer.Visibility = _activePage.Kind == "Blank" ? Visibility.Visible : Visibility.Collapsed; PageHost.Width = w; PageHost.Height = h; MainInkCanvas.Width = w; MainInkCanvas.Height = h; LaserInkCanvas.Width = w; LaserInkCanvas.Height = h; CursorCanvas.Width = w; CursorCanvas.Height = h; Workspace.Width = w; Workspace.Height = h; Workspace.UpdateLayout(); UpdateCanvasCentering(); }
        private void AutoExpandIfNeeded(Rect b) { if (_activePage == null || _activePage.Kind != "Blank" || !_settings.AutoExpandInfinite || _activePage.PageSizePreset != 0) return; bool ex = false; if (b.Right > PageHost.Width - 180) { _activePage.CustomPageWidth = Math.Min(18000, Math.Max(PageHost.Width + 600, b.Right + 400)); ex = true; } if (b.Bottom > PageHost.Height - 180) { _activePage.CustomPageHeight = Math.Min(18000, Math.Max(PageHost.Height + 600, b.Bottom + 400)); ex = true; } if (ex) RefreshBounds(); }
        private void CornerResizer_DragDelta(object sender, DragDeltaEventArgs e) { if (_activePage == null || _activePage.Kind != "Blank") return; _activePage.CustomPageWidth = Math.Clamp(PageHost.Width + e.HorizontalChange, 200, 18000); _activePage.CustomPageHeight = Math.Clamp(PageHost.Height + e.VerticalChange, 200, 18000); RefreshBounds(); TouchModified(); }

        private void UpdateGridBackground()
        {
            if (_activePage == null || _activePage.Kind != "Blank") return;
            Color cBg = SafeColor(_activePage.BgColor, SafeColor("#EDE5DC", Colors.White)); bool isL = IsColorLight(cBg);
            Color maj = isL ? Color.FromArgb(28, 20, 18, 16) : Color.FromArgb(22, 255, 255, 255), min = isL ? Color.FromArgb(14, 20, 18, 16) : Color.FromArgb(11, 255, 255, 255);
            PageHost.BorderBrush = new SolidColorBrush(isL ? Color.FromArgb(38, 20, 18, 16) : Color.FromArgb(35, 255, 255, 255));
            var dpi = VisualTreeHelper.GetDpi(this); double sx = dpi.DpiScaleX > 0 ? dpi.DpiScaleX : 1.0, sy = dpi.DpiScaleY > 0 ? dpi.DpiScaleY : 1.0, px = 1.0 / sx, py = 1.0 / sy;
            double SX(double v) => Math.Floor(v * sx) / sx + px * 0.5; double SY(double v) => Math.Floor(v * sy) / sy + py * 0.5;
            double rg = _activePage.GridGap >= 8 ? _activePage.GridGap : 40.0, g = Math.Max(8.0, Math.Round(rg * sy) / sy);
            var grp = new DrawingGroup(); var mp = new Pen(new SolidColorBrush(min), py); var Mp = new Pen(new SolidColorBrush(maj), py); var gg = new GeometryGroup(); var gm = new GeometryGroup();
            if (_gridPattern == 7) { double ih = Math.Round((g * 1.7320508) * sy) / sy, tw = g * 2; grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, tw, ih)) }); gm.Children.Add(new LineGeometry(new Point(SX(g), 0), new Point(SX(g), ih))); gm.Children.Add(new LineGeometry(new Point(0, ih * 0.25), new Point(tw, ih * 0.75))); gm.Children.Add(new LineGeometry(new Point(0, ih * 0.75), new Point(tw, ih * 0.25))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, tw, ih), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 8) { double q = g / 2, h = g * 0.8660254, tw = g * 2, th = h * 2; grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, tw, th)) }); gm.Children.Add(new LineGeometry(new Point(q, 0), new Point(g * 1.5, 0))); gm.Children.Add(new LineGeometry(new Point(g * 1.5, 0), new Point(tw, h))); gm.Children.Add(new LineGeometry(new Point(tw, h), new Point(g * 1.5, th))); gm.Children.Add(new LineGeometry(new Point(g * 1.5, th), new Point(q, th))); gm.Children.Add(new LineGeometry(new Point(q, th), new Point(0, h))); gm.Children.Add(new LineGeometry(new Point(0, h), new Point(q, 0))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, tw, th), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 1) { double y = SY(g * 0.5); grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, g, g)) }); gm.Children.Add(new LineGeometry(new Point(0, y), new Point(g, y))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, g, g), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 2) { double ng = Math.Max(6, Math.Round((rg * 0.6) * sy) / sy), y = SY(ng * 0.5); grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, ng, ng)) }); gm.Children.Add(new LineGeometry(new Point(0, y), new Point(ng, y))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, ng, ng), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 3) { grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, g, g)) }); gm.Children.Add(new LineGeometry(new Point(SX(0), 0), new Point(SX(0), g))); gm.Children.Add(new LineGeometry(new Point(0, SY(0)), new Point(g, SY(0)))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, g, g), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 4) { double hf = Math.Max(4, Math.Round((g * 0.5) * sy) / sy), t = hf * 2; grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, t, t)) }); gm.Children.Add(new LineGeometry(new Point(SX(0), 0), new Point(SX(0), t))); gm.Children.Add(new LineGeometry(new Point(0, SY(0)), new Point(t, SY(0)))); gg.Children.Add(new LineGeometry(new Point(SX(hf), 0), new Point(SX(hf), t))); gg.Children.Add(new LineGeometry(new Point(0, SY(hf)), new Point(t, SY(hf)))); grp.Children.Add(new GeometryDrawing { Pen = mp, Geometry = gg }); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, t, t), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 5) { grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, g, g)) }); grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(maj), Geometry = new EllipseGeometry(new Point(SX(g * 0.5), SY(g * 0.5)), 1.35, 1.35) }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, g, g), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 6) { double cx = SX(g * 0.5), cy = SY(g * 0.5); grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, g, g)) }); gm.Children.Add(new LineGeometry(new Point(cx - 3, cy), new Point(cx + 3, cy))); gm.Children.Add(new LineGeometry(new Point(cx, cy - 3), new Point(cx, cy + 3))); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, g, g), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            if (_gridPattern == 9) { double q = Math.Max(4, Math.Round((g * 0.25) * sy) / sy), t = q * 4; grp.Children.Add(new GeometryDrawing { Brush = new SolidColorBrush(cBg), Geometry = new RectangleGeometry(new Rect(0, 0, t, t)) }); gm.Children.Add(new LineGeometry(new Point(SX(0), 0), new Point(SX(0), t))); gm.Children.Add(new LineGeometry(new Point(0, SY(0)), new Point(t, SY(0)))); for (int k = 1; k <= 3; k++) { gg.Children.Add(new LineGeometry(new Point(SX(q * k), 0), new Point(SX(q * k), t))); gg.Children.Add(new LineGeometry(new Point(0, SY(q * k)), new Point(t, SY(q * k)))); } grp.Children.Add(new GeometryDrawing { Pen = mp, Geometry = gg }); grp.Children.Add(new GeometryDrawing { Pen = Mp, Geometry = gm }); PageHost.Background = new DrawingBrush { TileMode = TileMode.Tile, Viewport = new Rect(0, 0, t, t), ViewportUnits = BrushMappingMode.Absolute, Drawing = grp }; return; }
            PageHost.Background = new SolidColorBrush(cBg);
        }

        // ================= WINDOW-LEVEL STYLUS PROXIMITY & WACOM ERASER DETECTION =================
        private void Window_StylusInRange(object sender, StylusEventArgs e)
        {
            if (e.StylusDevice.TabletDevice.Type != TabletDeviceType.Stylus) return;
            _penInRange = true; _lastLaserActivityUtc = DateTime.UtcNow;
            if (_settings.LaserProximityMode == "HoldWhileInProximity") CancelLaserGroupFade();
        }

        private void Window_StylusOutOfRange(object sender, StylusEventArgs e)
        {
            if (e.StylusDevice.TabletDevice.Type != TabletDeviceType.Stylus) return;
            _penInRange = false; _isLaserDrawing = false;
            CustomDotCursor.Visibility = Visibility.Hidden;
            ExitManualEraseMode();
            if (LaserInkCanvas.Strokes.Count > 0 && !_settings.LaserPermanent && _settings.LaserProximityMode == "HoldWhileInProximity")
                RestartLaserHoldTimer();
        }

        private void Window_PreviewStylusInAirMove(object sender, StylusEventArgs e)
        {
            if (e.StylusDevice.TabletDevice.Type != TabletDeviceType.Stylus) return;
            _penInRange = true; _lastLaserActivityUtc = DateTime.UtcNow;
            if (_settings.PenSignalDiagnostic) { var down = string.Join(",", e.StylusDevice.StylusButtons.Cast<StylusButton>().Where(x => x.StylusButtonState == StylusButtonState.Down).Select(x => x.Name)); ShowIslandPulse($"Inv={e.StylusDevice.Inverted} Btn=[{down}] RMB={Mouse.RightButton}", Colors.Gold); }
            if (LaserBtn.IsChecked == true)
            {
                if (_settings.LaserProximityMode == "HoldWhileInProximity") CancelLaserGroupFade();
                Point p = e.GetPosition(CursorCanvas);
                if (p.X >= 0 && p.Y >= 0 && p.X <= CursorCanvas.Width && p.Y <= CursorCanvas.Height) UpdateCursorAtPoint(p);
                else CustomDotCursor.Visibility = Visibility.Hidden;
                return;
            }
            if (NotebookView.Visibility == Visibility.Visible)
            {
                if (IsStylusAnyEraseActive(e, out string reason)) { EnterManualEraseMode(reason); }
                else if (_isManualErasing) { ExitManualEraseMode(); }
                Point p = e.GetPosition(CursorCanvas);
                if (p.X >= 0 && p.Y >= 0 && p.X <= CursorCanvas.Width && p.Y <= CursorCanvas.Height) UpdateCursorAtPoint(p);
            }
        }

        private void Window_PreviewStylusMove(object sender, StylusEventArgs e)
        {
            if (e.StylusDevice.TabletDevice.Type != TabletDeviceType.Stylus) return;
            _penInRange = true; _lastLaserActivityUtc = DateTime.UtcNow;
            if (LaserBtn.IsChecked == true) UpdateCursorAtPoint(e.GetPosition(CursorCanvas));
        }

        private void Window_PreviewStylusButtonDown(object sender, StylusButtonEventArgs e)
        {
            if (e.StylusButton == null || e.StylusButton.Guid == StylusPointProperties.TipButton.Id) return;
            if (_settings.PenSignalDiagnostic) ShowIslandPulse($"BtnDown: {e.StylusButton.Name}", Colors.Orange);
            if (_settings.StylusTapToggleEraser)
            {
                ToggleEraserTool();
                ShowIslandPulse(EraserBtn.IsChecked == true ? "Eraser ON" : "Pen ON", SafeColor("#A33830", Colors.Red));
                e.Handled = true; return;
            }
            EnterManualEraseMode($"Btn:{e.StylusButton.Name}");
        }

        private void Window_PreviewStylusButtonUp(object sender, StylusButtonEventArgs e)
        {
            if (_settings.PenSignalDiagnostic && e.StylusButton != null && e.StylusButton.Guid != StylusPointProperties.TipButton.Id) ShowIslandPulse($"BtnUp: {e.StylusButton.Name}", Colors.SkyBlue);
            if (!_settings.StylusTapToggleEraser && _isManualErasing && !IsStylusAnyEraseActive(e, out _)) ExitManualEraseMode();
        }

        private bool IsStylusAnyEraseActive(StylusEventArgs e, out string reason)
        {
            if (_wintabErase) { reason = "Wintab"; return true; }
            if (MainInkCanvas.SmoothPlugin.RawBarrelDown) { reason = "RawBarrel"; return true; }
            if (e?.StylusDevice == null) { reason = ""; return false; }
            if (e.StylusDevice.Inverted) { reason = "Inverted"; return true; }
            foreach (StylusButton btn in e.StylusDevice.StylusButtons)
                if (btn.Guid != StylusPointProperties.TipButton.Id && btn.StylusButtonState == StylusButtonState.Down) { reason = btn.Name; return true; }
            try
            {
                var pts = e.GetStylusPoints(MainInkCanvas);
                if (pts != null)
                {
                    for (int i = 0; i < pts.Count; i++)
                    {
                        var p = pts[i];
                        if (p.HasProperty(StylusPointProperties.BarrelButton) && p.GetPropertyValue(StylusPointProperties.BarrelButton) != 0) { reason = "PktBarrel"; return true; }
                        if (p.HasProperty(StylusPointProperties.SecondaryTipButton) && p.GetPropertyValue(StylusPointProperties.SecondaryTipButton) != 0) { reason = "SecTip"; return true; }
                    }
                }
            }
            catch { }
            if (e.StylusDevice.TabletDevice.Type == TabletDeviceType.Stylus && Mouse.RightButton == MouseButtonState.Pressed) { reason = "RightClick"; return true; }
            reason = ""; return false;
        }

        private void EraseAtPoint(Point pt)
        {
            if (MainInkCanvas == null || MainInkCanvas.Strokes.Count == 0) return;
            if (_wintabErase && !_wintabTip && Mouse.LeftButton != MouseButtonState.Pressed) return;
            if (_settings.StrokeEraserEnabled) { var hits = MainInkCanvas.Strokes.HitTest(pt, Math.Max(12.0, SizeSlider.Value * 3.5)); if (hits.Count > 0) MainInkCanvas.Strokes.Remove(hits); }
            else { double r = Math.Max(8.0, SizeSlider.Value * 3.5); MainInkCanvas.Strokes.Erase(new[] { pt }, new EllipseStylusShape(r, r)); }
        }

        private void EnterManualEraseMode(string reason) { if (LaserBtn.IsChecked != true && !_isManualErasing) { _isManualErasing = true; MainInkCanvas.SmoothPlugin.IsInkMode = false; MainInkCanvas.EditingMode = InkCanvasEditingMode.None; UpdateCursor(); ShowIslandPulse(_settings.PenSignalDiagnostic ? $"Erase ({reason})" : "Eraser", SafeColor("#A33830", Colors.Red)); } }
        private DateTime _lastToggleUtc;
        private void ToggleEraserTool() { if ((DateTime.UtcNow - _lastToggleUtc).TotalMilliseconds < 400) return; _lastToggleUtc = DateTime.UtcNow; if (EraserBtn.IsChecked == true) PenBtn.IsChecked = true; else EraserBtn.IsChecked = true; }
        private void ExitManualEraseMode() { if (_isManualErasing && !_wintabErase) { _isManualErasing = false; ApplyPenAttributes(); } }

        private void InkCanvas_PreviewStylusDown(object sender, StylusDownEventArgs e)
        {
            IslandExpandToggle.IsChecked = false;
            if (_settings.PenOnly && e.StylusDevice.TabletDevice.Type == TabletDeviceType.Touch) { e.Handled = true; return; }
            bool erase = IsStylusAnyEraseActive(e, out string reason) || _isManualErasing;
            if (_settings.PenSignalDiagnostic) ShowIslandPulse($"Down Inv={e.StylusDevice.Inverted} Er={erase} {reason}", Colors.Gold);
            if (erase) { EnterManualEraseMode(reason); EraseAtPoint(e.GetPosition(MainInkCanvas)); e.Handled = true; return; }
            if (Keyboard.Modifiers == ModifierKeys.Control && PointerBtn.IsChecked != true && SelectBtn.IsChecked != true) { ProcessEyedropper(e.GetPosition(MainInkCanvas)); e.Handled = true; }
        }

        private void InkCanvas_PreviewStylusMove(object sender, StylusEventArgs e)
        {
            if (_settings.PenOnly && e.StylusDevice.TabletDevice.Type == TabletDeviceType.Touch) return;
            if (!e.InAir && (IsStylusAnyEraseActive(e, out string r) || _isManualErasing)) { EnterManualEraseMode(r); EraseAtPoint(e.GetPosition(MainInkCanvas)); e.Handled = true; UpdateCursorAtPoint(e.GetPosition(CursorCanvas)); return; }
            if (Keyboard.Modifiers == ModifierKeys.Control && !e.InAir && PointerBtn.IsChecked != true && SelectBtn.IsChecked != true) { ProcessEyedropper(e.GetPosition(MainInkCanvas)); e.Handled = true; }
            UpdateCursorAtPoint(e.GetPosition(CursorCanvas));
        }

        private void InkCanvas_PreviewStylusUp(object sender, StylusEventArgs e) { if (_isManualErasing) { if (!IsStylusAnyEraseActive(e, out _)) ExitManualEraseMode(); e.Handled = true; } }
        private void InkCanvas_StylusOutOfRange(object sender, StylusEventArgs e) { ExitManualEraseMode(); }
        private void InkCanvas_LostStylusCapture(object sender, StylusEventArgs e) { ExitManualEraseMode(); }

        private void MainInkCanvas_PreviewMouseRightButtonDown(object sender, MouseButtonEventArgs e)
        {
            IslandExpandToggle.IsChecked = false;
            if (_settings.PenSignalDiagnostic) ShowIslandPulse("MouseRightDown", Colors.Orange);
            if (_settings.StylusTapToggleEraser && e.StylusDevice != null) { ToggleEraserTool(); e.Handled = true; return; }
            EnterManualEraseMode("RightClick"); EraseAtPoint(e.GetPosition(MainInkCanvas)); MainInkCanvas.CaptureMouse(); e.Handled = true;
        }
        private void MainInkCanvas_PreviewMouseRightButtonUp(object sender, MouseButtonEventArgs e) { if (MainInkCanvas.IsMouseCaptured) MainInkCanvas.ReleaseMouseCapture(); if (_isManualErasing) { ExitManualEraseMode(); e.Handled = true; } }
        private void MainInkCanvas_LostMouseCapture(object sender, MouseEventArgs e) { ExitManualEraseMode(); }

        private void Tool_Checked(object sender, RoutedEventArgs e) { if (!_appLoaded || _isUpdatingUI || MainInkCanvas == null) return; SyncToolToUI(); }
        private void SyncToolToUI() { if (!_appLoaded || SizeSlider == null || ActiveColorIndicator == null) return; _isUpdatingUI = true; if (PenBtn.IsChecked == true) { SizeSlider.Value = _penSize; ActiveColorIndicator.Fill = new SolidColorBrush(_penColor); _settings.ActiveTool = "Pen"; } else if (HighlightBtn.IsChecked == true) { SizeSlider.Value = _highlightSize; ActiveColorIndicator.Fill = new SolidColorBrush(_highlightColor); _settings.ActiveTool = "Highlight"; } else if (LaserBtn.IsChecked == true) { SizeSlider.Value = _laserSize; ActiveColorIndicator.Fill = new SolidColorBrush(_laserColor); _settings.ActiveTool = "Laser"; } else if (PointerBtn.IsChecked == true) _settings.ActiveTool = "Pointer"; else if (SelectBtn.IsChecked == true) _settings.ActiveTool = "Select"; else if (EraserBtn.IsChecked == true) _settings.ActiveTool = "Eraser"; _isUpdatingUI = false; ApplyPenAttributes(); UpdateIslandTelemetry(); ScheduleSave(); }
        private void Size_Changed(object sender, RoutedPropertyChangedEventArgs<double> e) { if (!_appLoaded || _isUpdatingUI) return; double s = SizeSlider.Value; if (PenBtn.IsChecked == true) { _penSize = s; _settings.PenSize = s; } else if (HighlightBtn.IsChecked == true) { _highlightSize = s; _settings.HighlightSize = s; } else if (LaserBtn.IsChecked == true) { _laserSize = s; _settings.LaserSize = s; } ApplyPenAttributes(); UpdateIslandTelemetry(); ScheduleSave(); }

        private void StartPanning(MouseEventArgs e) { if (MainInkCanvas != null) MainInkCanvas.EditingMode = InkCanvasEditingMode.None; _isPanning = true; _panStart = e.GetPosition(this); _panScrollX = MainScroll.HorizontalOffset; _panScrollY = MainScroll.VerticalOffset; MainScroll.CaptureMouse(); MainScroll.Cursor = Cursors.ScrollAll; }
        private void StopPanning() { _isPanning = false; if (MainScroll.IsMouseCaptured) MainScroll.ReleaseMouseCapture(); MainScroll.Cursor = Cursors.Arrow; ApplyPenAttributes(); }

        private void MainInkCanvas_PreviewMouseDown(object sender, MouseButtonEventArgs e)
        {
            IslandExpandToggle.IsChecked = false;
            if (_spaceDown && e.LeftButton == MouseButtonState.Pressed) { StartPanning(e); e.Handled = true; return; }
            if (e.LeftButton != MouseButtonState.Pressed) return;
            if (_isManualErasing || e.RightButton == MouseButtonState.Pressed) { EnterManualEraseMode("RightClick"); EraseAtPoint(e.GetPosition(MainInkCanvas)); e.Handled = true; return; }
            bool sp = (PointerBtn.IsChecked == true || SelectBtn.IsChecked == true);
            if (Keyboard.Modifiers == ModifierKeys.Control && !sp) { ProcessEyedropper(e.GetPosition(MainInkCanvas)); e.Handled = true; return; }
            if (sp)
            {
                Point pt = e.GetPosition(MainInkCanvas); var hs = MainInkCanvas.HitTestSelection(pt); var hits = MainInkCanvas.Strokes.HitTest(pt, 5.0);
                if (Keyboard.Modifiers == ModifierKeys.Control) { if (hits.Count > 0) { var sel = MainInkCanvas.GetSelectedStrokes(); var t = hits[hits.Count - 1]; if (sel.Contains(t)) sel.Remove(t); else sel.Add(t); MainInkCanvas.Select(sel); } e.Handled = true; return; }
                if (Keyboard.Modifiers == ModifierKeys.Alt && MainInkCanvas.GetSelectedStrokes().Count > 0 && hs != InkCanvasSelectionHitResult.None) { _isAltCloning = true; var cl = MainInkCanvas.GetSelectedStrokes().Clone(); MainInkCanvas.Strokes.Add(cl); MainInkCanvas.Select(cl); _undo.Push(new UndoAction { Added = cl, Removed = new StrokeCollection() }); _redo.Clear(); UpdateUndoRedoButtons(); _isAltCloning = false; return; }
                if (PointerBtn.IsChecked == true && hs == InkCanvasSelectionHitResult.None && hits.Count == 0) { MainInkCanvas.Select(new StrokeCollection()); StartPanning(e); e.Handled = true; }
            }
        }

        private void MainInkCanvas_PreviewMouseMove(object sender, MouseEventArgs e)
        {
            if (_isManualErasing || e.RightButton == MouseButtonState.Pressed) { EraseAtPoint(e.GetPosition(MainInkCanvas)); UpdateCursorAtPoint(e.GetPosition(CursorCanvas)); e.Handled = true; return; }
            if (Keyboard.Modifiers == ModifierKeys.Control && e.LeftButton == MouseButtonState.Pressed && PointerBtn.IsChecked != true && SelectBtn.IsChecked != true) { ProcessEyedropper(e.GetPosition(MainInkCanvas)); e.Handled = true; }
        }

        private void ProcessEyedropper(Point pt) { var h = MainInkCanvas.Strokes.HitTest(pt, 5.0); if (h.Count > 0) { Color c = h[h.Count - 1].DrawingAttributes.Color; string x = string.Format("#{0:X2}{1:X2}{2:X2}", c.R, c.G, c.B); SetInkColor(x); ShowIslandPulse($"Sampled {x}", c); } }

        private void ApplyPenAttributes()
        {
            if (!_appLoaded || MainInkCanvas == null || LaserInkCanvas == null || ActiveColorIndicator == null || SizeSlider == null) return;
            Color act = ((SolidColorBrush)ActiveColorIndicator.Fill).Color; double sz = SizeSlider.Value; bool ign = !_settings.PressureEnabled; Cursor cur = _settings.CursorStyle == "Arrow" ? Cursors.Arrow : Cursors.None;
            byte pA = _settings.EnableCustomOpacity ? (byte)(255 * (_settings.CustomOpacityValue / 100.0)) : (byte)255, hA = _settings.EnableCustomOpacity ? pA : (byte)105;
            MainInkCanvas.EditingModeInverted = InkCanvasEditingMode.None;
            MainInkCanvas.SmoothPlugin.IsInkMode = (PenBtn.IsChecked == true || HighlightBtn.IsChecked == true) && !_isManualErasing;

            if (LaserBtn.IsChecked == true)
            {
                MainInkCanvas.IsHitTestVisible = false; LaserInkCanvas.IsHitTestVisible = true; LaserInkCanvas.EditingMode = InkCanvasEditingMode.None;
                LaserInkCanvas.LaserRenderer.SetColors(_laserCoreColor, _laserGlowColor);
                LaserInkCanvas.DefaultDrawingAttributes = new DrawingAttributes { Color = _laserCoreColor, Width = sz, Height = sz, FitToCurve = true, StylusTip = StylusTip.Ellipse, IgnorePressure = true };
                LaserInkCanvas.Cursor = cur;
            }
            else
            {
                LaserInkCanvas.IsHitTestVisible = false; MainInkCanvas.IsHitTestVisible = true;
                if (PointerBtn.IsChecked == true) { MainInkCanvas.EditingMode = InkCanvasEditingMode.Select; MainInkCanvas.Cursor = Cursors.Arrow; }
                else if (SelectBtn.IsChecked == true) { MainInkCanvas.EditingMode = InkCanvasEditingMode.Select; MainInkCanvas.Cursor = Cursors.Cross; }
                else if (PenBtn.IsChecked == true) { MainInkCanvas.EditingMode = InkCanvasEditingMode.Ink; MainInkCanvas.DefaultDrawingAttributes = new DrawingAttributes { Color = Color.FromArgb(pA, act.R, act.G, act.B), Width = sz, Height = sz, FitToCurve = true, IgnorePressure = ign, StylusTip = StylusTip.Ellipse }; MainInkCanvas.Cursor = cur; }
                else if (HighlightBtn.IsChecked == true) { MainInkCanvas.EditingMode = InkCanvasEditingMode.Ink; MainInkCanvas.DefaultDrawingAttributes = new DrawingAttributes { Color = Color.FromArgb(hA, act.R, act.G, act.B), Width = sz * 3, Height = sz * 3, IsHighlighter = true, FitToCurve = true, StylusTip = StylusTip.Ellipse, IgnorePressure = true }; MainInkCanvas.Cursor = cur; }
                else if (EraserBtn.IsChecked == true) { MainInkCanvas.EditingMode = _settings.StrokeEraserEnabled ? InkCanvasEditingMode.EraseByStroke : InkCanvasEditingMode.EraseByPoint; if (!_settings.StrokeEraserEnabled) MainInkCanvas.EraserShape = new EllipseStylusShape(sz * 4, sz * 4); MainInkCanvas.Cursor = cur; }
            }
            if (_isManualErasing) MainInkCanvas.EditingMode = InkCanvasEditingMode.None;
            UpdateCursor();
        }

        private void ColorBtn_Click(object sender, RoutedEventArgs e) { ColorPopup.IsOpen = true; }

        // ================= LASER LIVE GLOW + TRUE PROXIMITY HOLD =================
        private void LaserInkCanvas_StylusLeave(object sender, StylusEventArgs e) { CustomDotCursor.Visibility = Visibility.Hidden; }
        private Stroke _liveCore, _liveGlow;
        private int _fadeGen;

        private void BeginLaser(Point p)
        {
            IslandExpandToggle.IsChecked = false; EndLaser();
            _isLaserDrawing = true; _lastLaserActivityUtc = DateTime.UtcNow; CancelLaserGroupFade();
            double w = SizeSlider.Value;
            var core = new DrawingAttributes { Color = _laserCoreColor, Width = w, Height = w, FitToCurve = true, IgnorePressure = true };
            var glow = core.Clone(); glow.Width = glow.Height = w * 2.6; glow.Color = Color.FromArgb(110, _laserGlowColor.R, _laserGlowColor.G, _laserGlowColor.B);
            _liveGlow = new Stroke(new StylusPointCollection { new StylusPoint(p.X, p.Y) }, glow);
            _liveCore = new Stroke(new StylusPointCollection { new StylusPoint(p.X, p.Y) }, core);
            LaserInkCanvas.Strokes.Add(_liveGlow); LaserInkCanvas.Strokes.Add(_liveCore);
        }
        private void MoveLaser(Point p)
        {
            if (_liveCore == null) return;
            _liveGlow.StylusPoints.Add(new StylusPoint(p.X, p.Y)); _liveCore.StylusPoints.Add(new StylusPoint(p.X, p.Y));
            _lastLaserActivityUtc = DateTime.UtcNow;
        }
        private void EndLaser()
        {
            if (_liveCore == null) return;
            if (_settings.LaserProximityMode == "PerStrokeIndependent")
            {
                foreach (var st in new[] { _liveGlow, _liveCore }) _laserStrokes.Add(new LaserStrokeMeta { Stroke = st, BaseColor = st.DrawingAttributes.Color });
                _laserPerStrokeTimer.Start();
            }
            _liveCore = null; _liveGlow = null; _isLaserDrawing = false; _lastLaserActivityUtc = DateTime.UtcNow;
            RestartLaserHoldTimer();
        }
        private void LaserInkCanvas_PreviewStylusDown(object sender, StylusDownEventArgs e) { if (_settings.PenOnly && e.StylusDevice.TabletDevice.Type == TabletDeviceType.Touch) { e.Handled = true; return; } _penInRange = e.StylusDevice.TabletDevice.Type == TabletDeviceType.Stylus; BeginLaser(e.GetPosition(LaserInkCanvas)); Stylus.Capture(LaserInkCanvas); }
        private void LaserInkCanvas_PreviewStylusMove(object sender, StylusEventArgs e) { if (_liveCore == null || e.InAir) return; foreach (var sp in e.GetStylusPoints(LaserInkCanvas)) MoveLaser(new Point(sp.X, sp.Y)); UpdateCursorAtPoint(e.GetPosition(CursorCanvas)); }
        private void LaserInkCanvas_PreviewStylusUp(object sender, StylusEventArgs e) { EndLaser(); LaserInkCanvas.ReleaseStylusCapture(); }
        private void LaserInkCanvas_LostStylusCapture(object sender, StylusEventArgs e) { EndLaser(); }
        private void LaserInkCanvas_PreviewMouseDown(object sender, MouseButtonEventArgs e) { if (e.StylusDevice != null || e.ChangedButton != MouseButton.Left || _spaceDown) return; BeginLaser(e.GetPosition(LaserInkCanvas)); LaserInkCanvas.CaptureMouse(); }
        private void LaserInkCanvas_PreviewMouseMove(object sender, MouseEventArgs e) { if (e.StylusDevice == null && e.LeftButton == MouseButtonState.Pressed) MoveLaser(e.GetPosition(LaserInkCanvas)); }
        private void LaserInkCanvas_PreviewMouseUp(object sender, MouseButtonEventArgs e) { if (e.StylusDevice != null) return; EndLaser(); LaserInkCanvas.ReleaseMouseCapture(); }
        private void LaserInkCanvas_LostMouseCapture(object sender, MouseEventArgs e) { if (e.StylusDevice == null) EndLaser(); }

        private void ClearLaserStrokes() { _liveCore = null; _liveGlow = null; _isLaserDrawing = false; _laserPerStrokeTimer.Stop(); _laserStrokes.Clear(); CancelLaserGroupFade(); LaserInkCanvas.Strokes.Clear(); }
        private void CancelLaserGroupFade() { _fadeGen++; _laserHoldTimer.Stop(); LaserInkCanvas.BeginAnimation(UIElement.OpacityProperty, null); LaserInkCanvas.Opacity = 1.0; }

        private void RestartLaserHoldTimer()
        {
            if (_settings.LaserPermanent || LaserInkCanvas.Strokes.Count == 0 || _settings.LaserProximityMode == "PerStrokeIndependent") return;
            if (_settings.LaserProximityMode == "HoldWhileInProximity" && PenNear) { CancelLaserGroupFade(); return; }
            _laserHoldTimer.Stop(); _laserHoldTimer.Interval = TimeSpan.FromSeconds(Math.Max(0.1, _settings.LaserHoldDelay)); _laserHoldTimer.Start();
        }

        private void LaserHold_Tick(object sender, EventArgs e)
        {
            _laserHoldTimer.Stop();
            if (_settings.LaserPermanent || _isLaserDrawing) return;
            if (_settings.LaserProximityMode == "HoldWhileInProximity" && PenNear) return;
            if (LaserInkCanvas.Strokes.Count == 0) return;
            var anim = new DoubleAnimation(1.0, 0.0, new Duration(TimeSpan.FromSeconds(Math.Max(0.1, _settings.LaserFadeDuration))));
            int gen = ++_fadeGen; anim.Completed += (s, args) => { if (gen != _fadeGen) return; _isUpdatingUI = true; LaserInkCanvas.Strokes.Clear(); _laserStrokes.Clear(); _isUpdatingUI = false; LaserInkCanvas.BeginAnimation(UIElement.OpacityProperty, null); LaserInkCanvas.Opacity = 1.0; };
            LaserInkCanvas.BeginAnimation(UIElement.OpacityProperty, anim);
        }

        private void LaserInkCanvas_StrokesChanged(object sender, StrokeCollectionChangedEventArgs e)
        {
            if (_isUpdatingUI || e.Added.Count == 0) return;
            _isUpdatingUI = true;
            foreach (Stroke core in e.Added)
            {
                var gDa = core.DrawingAttributes.Clone(); gDa.Width = core.DrawingAttributes.Width * 2.6; gDa.Height = core.DrawingAttributes.Height * 2.6; gDa.Color = Color.FromArgb(110, _laserGlowColor.R, _laserGlowColor.G, _laserGlowColor.B);
                var glow = new Stroke(core.StylusPoints.Clone(), gDa); int idx = LaserInkCanvas.Strokes.IndexOf(core);
                if (idx >= 0) LaserInkCanvas.Strokes.Insert(idx, glow); else LaserInkCanvas.Strokes.Add(glow);
                if (_settings.LaserProximityMode == "PerStrokeIndependent") { _laserStrokes.Add(new LaserStrokeMeta { Stroke = glow, BaseColor = gDa.Color }); _laserStrokes.Add(new LaserStrokeMeta { Stroke = core, BaseColor = core.DrawingAttributes.Color }); }
            }
            _isUpdatingUI = false; _lastLaserActivityUtc = DateTime.UtcNow;
            if (_settings.LaserProximityMode == "PerStrokeIndependent") { if (!_laserPerStrokeTimer.IsEnabled) _laserPerStrokeTimer.Start(); }
            else { CancelLaserGroupFade(); RestartLaserHoldTimer(); }
        }

        private void LaserPerStroke_Tick(object sender, EventArgs e)
        {
            if (_laserStrokes.Count == 0 || _settings.LaserPermanent) { _laserPerStrokeTimer.Stop(); return; }
            double dt = 0.055, hold = Math.Max(0.1, _settings.LaserHoldDelay), fade = Math.Max(0.1, _settings.LaserFadeDuration); var rem = new List<LaserStrokeMeta>();
            foreach (var m in _laserStrokes) { if (!_isLaserDrawing) m.AccumulatedSeconds += dt; if (m.AccumulatedSeconds > hold) { double t = (m.AccumulatedSeconds - hold) / fade; if (t >= 1.0) rem.Add(m); else m.Stroke.DrawingAttributes.Color = Color.FromArgb((byte)Math.Clamp(m.BaseColor.A * (1.0 - t), 1, 255), m.BaseColor.R, m.BaseColor.G, m.BaseColor.B); } }
            if (rem.Count > 0) { _isUpdatingUI = true; foreach (var m in rem) { _laserStrokes.Remove(m); LaserInkCanvas.Strokes.Remove(m.Stroke); } _isUpdatingUI = false; if (_laserStrokes.Count == 0) _laserPerStrokeTimer.Stop(); }
        }

        private void EnforceStrokeZOrder() { if (MainInkCanvas == null || MainInkCanvas.Strokes.Count == 0) return; bool sn = false, nf = false; foreach (var s in MainInkCanvas.Strokes) { if (s.DrawingAttributes.IsHighlighter) { if (sn) { nf = true; break; } } else sn = true; } if (!nf) return; var h = new StrokeCollection(); var n = new StrokeCollection(); foreach (var s in MainInkCanvas.Strokes) { if (s.DrawingAttributes.IsHighlighter) h.Add(s); else n.Add(s); } var sel = MainInkCanvas.GetSelectedStrokes(); _isUpdatingUI = true; MainInkCanvas.Strokes.Clear(); MainInkCanvas.Strokes.Add(h); MainInkCanvas.Strokes.Add(n); _isUpdatingUI = false; if (sel != null && sel.Count > 0) MainInkCanvas.Select(sel); }

        private void MainInkCanvas_StrokesChanged(object sender, StrokeCollectionChangedEventArgs e)
        {
            if (_isUndoRedoActive || _isUpdatingUI || _isSmoothing || _isAltCloning) return;
            var fA = new StrokeCollection(e.Added); var fR = new StrokeCollection(e.Removed);
            if (e.Added.Count > 0 && PenBtn.IsChecked == true && !Keyboard.Modifiers.HasFlag(ModifierKeys.Control))
            {
                bool sh = Keyboard.Modifiers.HasFlag(ModifierKeys.Shift), rep = false; var nl = new StrokeCollection();
                foreach (var st in e.Added)
                {
                    if (sh) { nl.Add(RecognizeShape(st)); rep = true; continue; }
                    if (_settings.ScribbleEraseEnabled && IsScribble(st)) { var pts = st.StylusPoints.Select(p => (Point)p).ToList(); Rect sb = st.GetBounds(); var hits = MainInkCanvas.Strokes.Where(s => s != st && !e.Added.Contains(s) && s.GetBounds().IntersectsWith(sb) && pts.Any(pt => s.HitTest(pt, 6.0))).ToList(); if (hits.Count > 0) { rep = true; foreach (var hx in hits) fR.Add(hx); continue; } }
                    nl.Add(st);
                }
                if (rep) { _isSmoothing = true; MainInkCanvas.Strokes.Remove(e.Added); foreach (var hx in fR) if (MainInkCanvas.Strokes.Contains(hx)) MainInkCanvas.Strokes.Remove(hx); if (nl.Count > 0) MainInkCanvas.Strokes.Add(nl); fA = nl; _isSmoothing = false; }
            }
            if (fA.Count > 0) AutoExpandIfNeeded(fA.GetBounds());
            if (fA.Count > 0 || fR.Count > 0) { _undo.Push(new UndoAction { Added = fA, Removed = fR }); _redo.Clear(); UpdateUndoRedoButtons(); }
            EnforceStrokeZOrder(); TouchModified();
        }

        private Stroke RecognizeShape(Stroke input) { var pts = input.StylusPoints; if (pts.Count < 8) return input; Point st = (Point)pts[0], en = (Point)pts[pts.Count - 1]; Rect b = input.GetBounds(); double dE = Math.Sqrt((en.X - st.X) * (en.X - st.X) + (en.Y - st.Y) * (en.Y - st.Y)), len = 0; for (int i = 1; i < pts.Count; i++) { double dx = pts[i].X - pts[i - 1].X, dy = pts[i].Y - pts[i - 1].Y; len += Math.Sqrt(dx * dx + dy * dy); } if (dE < Math.Max(20.0, (b.Width + b.Height) * 0.16) && b.Width > 12 && b.Height > 12) { double db = 0; foreach (StylusPoint p in pts) db += Math.Min(Math.Min(Math.Abs(p.X - b.Left), Math.Abs(p.X - b.Right)), Math.Min(Math.Abs(p.Y - b.Top), Math.Abs(p.Y - b.Bottom))); bool ir = (db / pts.Count) < Math.Max(b.Width, b.Height) * 0.12; var da = input.DrawingAttributes.Clone(); da.IgnorePressure = true; var sp = new StylusPointCollection(); if (!ir) { double cx = b.Left + b.Width / 2, cy = b.Top + b.Height / 2; for (int i = 0; i <= 360; i += 5) sp.Add(new StylusPoint(cx + (b.Width / 2) * Math.Cos(i * Math.PI / 180), cy + (b.Height / 2) * Math.Sin(i * Math.PI / 180))); } else { double l = b.Left, t = b.Top, r = b.Right, bt = b.Bottom, rd = Math.Min(12, Math.Min(b.Width / 4, b.Height / 4)); for (double x = l + rd; x <= r - rd; x += 5) sp.Add(new StylusPoint(x, t)); for (int a = 270; a <= 360; a += 5) sp.Add(new StylusPoint(r - rd + rd * Math.Cos(a * Math.PI / 180), t + rd + rd * Math.Sin(a * Math.PI / 180))); for (double y = t + rd; y <= bt - rd; y += 5) sp.Add(new StylusPoint(r, y)); for (int a = 0; a <= 90; a += 5) sp.Add(new StylusPoint(r - rd + rd * Math.Cos(a * Math.PI / 180), bt - rd + rd * Math.Sin(a * Math.PI / 180))); for (double x = r - rd; x >= l + rd; x -= 5) sp.Add(new StylusPoint(x, bt)); for (int a = 90; a <= 180; a += 5) sp.Add(new StylusPoint(l + rd + rd * Math.Cos(a * Math.PI / 180), bt - rd + rd * Math.Sin(a * Math.PI / 180))); for (double y = bt - rd; y >= t + rd; y -= 5) sp.Add(new StylusPoint(l, y)); for (int a = 180; a <= 270; a += 5) sp.Add(new StylusPoint(l + rd + rd * Math.Cos(a * Math.PI / 180), t + rd + rd * Math.Sin(a * Math.PI / 180))); sp.Add(new StylusPoint(l + rd, t)); } return new Stroke(sp, da); } if (len < dE * 1.25) { var da = input.DrawingAttributes.Clone(); da.IgnorePressure = true; return new Stroke(new StylusPointCollection { new StylusPoint(st.X, st.Y), new StylusPoint(en.X, en.Y) }, da); } return input; }
        private bool IsScribble(Stroke s) { var pts = s.StylusPoints; if (pts.Count < 18) return false; int turns = 0, dir = 0; double anchor = pts[0].X; foreach (var p in pts) { double d = p.X - anchor; if (Math.Abs(d) <= 2.5) continue; int nd = Math.Sign(d); if (dir != 0 && nd != dir) turns++; dir = nd; anchor = p.X; } var b = s.GetBounds(); return turns >= 5 && b.Width > 18 && b.Height < b.Width * 1.5; }

        private void MainInkCanvas_SelectionTransforming(object sender, InkCanvasSelectionEditingEventArgs e) { if (_liveStrokesBeforeMove == null) { _liveStrokesBeforeMove = MainInkCanvas.GetSelectedStrokes(); _clonedStrokesBeforeMove = _liveStrokesBeforeMove.Clone(); } }
        private void MainInkCanvas_SelectionTransformed(object sender, EventArgs e) { if (_liveStrokesBeforeMove == null) return; var mc = _liveStrokesBeforeMove.Clone(); _isUndoRedoActive = true; MainInkCanvas.Strokes.Remove(_liveStrokesBeforeMove); MainInkCanvas.Strokes.Add(mc); MainInkCanvas.Select(mc); _isUndoRedoActive = false; _undo.Push(new UndoAction { Added = mc, Removed = _clonedStrokesBeforeMove }); _redo.Clear(); UpdateUndoRedoButtons(); _liveStrokesBeforeMove = null; _clonedStrokesBeforeMove = null; TouchModified(); }
        private void UpdateUndoRedoButtons() { if (UndoBtn != null) UndoBtn.IsEnabled = _undo.Count > 0; if (RedoBtn != null) RedoBtn.IsEnabled = _redo.Count > 0; }
        private void UndoBtn_Click(object sender, RoutedEventArgs e) { PerformUndo(); }
        private void RedoBtn_Click(object sender, RoutedEventArgs e) { PerformRedo(); }
        private void PerformUndo() { if (_undo.Count == 0) return; _isUndoRedoActive = true; var a = _undo.Pop(); if (a.Added.Count > 0) MainInkCanvas.Strokes.Remove(a.Added); if (a.Removed.Count > 0) MainInkCanvas.Strokes.Add(a.Removed); _redo.Push(a); _isUndoRedoActive = false; UpdateUndoRedoButtons(); EnforceStrokeZOrder(); TouchModified(); }
        private void PerformRedo() { if (_redo.Count == 0) return; _isUndoRedoActive = true; var a = _redo.Pop(); if (a.Removed.Count > 0) MainInkCanvas.Strokes.Remove(a.Removed); if (a.Added.Count > 0) MainInkCanvas.Strokes.Add(a.Added); _undo.Push(a); _isUndoRedoActive = false; UpdateUndoRedoButtons(); EnforceStrokeZOrder(); TouchModified(); }
        private void ClearInk_Click(object sender, RoutedEventArgs e) { FileMenuToggle.IsChecked = false; if (MainInkCanvas.Strokes.Count > 0 && MessageBox.Show("Clear all ink on this page?", "Clear Ink", MessageBoxButton.YesNo, MessageBoxImage.Question) == MessageBoxResult.Yes) MainInkCanvas.Strokes.Clear(); }

        private void UpdateCursor() { if (CustomDotCursor == null) return; if (SelectBtn.IsChecked == true || PointerBtn.IsChecked == true || _spaceDown || _settings.CursorStyle == "Arrow") { CustomDotCursor.Visibility = Visibility.Hidden; return; } double sz = SizeSlider.Value; Color c = ((SolidColorBrush)ActiveColorIndicator.Fill).Color; if (LaserBtn.IsChecked == true) { CustomDotCursor.StrokeThickness = 2.5; CustomDotCursor.Stroke = new SolidColorBrush(Color.FromArgb(190, _laserGlowColor.R, _laserGlowColor.G, _laserGlowColor.B)); CustomDotCursor.Fill = new SolidColorBrush(_laserCoreColor); sz = Math.Max(9, sz + 5); } else if (EraserBtn.IsChecked == true || _isManualErasing) { sz = _settings.StrokeEraserEnabled ? 18 : sz * 4; CustomDotCursor.StrokeThickness = 1.4; CustomDotCursor.Stroke = new SolidColorBrush(Colors.Gray); CustomDotCursor.Fill = new SolidColorBrush(Color.FromArgb(85, 255, 255, 255)); } else { if (HighlightBtn.IsChecked == true) { sz *= 3; c = Color.FromArgb(90, c.R, c.G, c.B); } CustomDotCursor.StrokeThickness = 0; CustomDotCursor.Fill = new SolidColorBrush(Color.FromArgb(180, c.R, c.G, c.B)); } CustomDotCursor.Width = sz; CustomDotCursor.Height = sz; ApplyPointerStyle(); }
        private void ApplyPointerStyle()
        {
            string style = _settings.CursorStyle;
            if (style == "Brush" || LaserBtn.IsChecked == true || EraserBtn.IsChecked == true || _isManualErasing) return;
            Color ink = ((SolidColorBrush)ActiveColorIndicator.Fill).Color;
            Color c = _settings.CursorUsesInk ? Color.FromRgb(ink.R, ink.G, ink.B) : SafeColor(_settings.CursorHex, Colors.Crimson);
            var brush = new SolidColorBrush(c);
            double size = _settings.CursorSize / Math.Max(0.25, _zoom); // same size on screen at any zoom
            CustomDotCursor.StrokeThickness = 0;
            CustomDotCursor.Fill = brush;
            if (style == "Ring") { size *= 1.8; CustomDotCursor.Fill = Brushes.Transparent; CustomDotCursor.Stroke = brush; CustomDotCursor.StrokeThickness = 1.5 / Math.Max(0.25, _zoom); }
            if (style == "Cross")
            {
                size *= 2.5;
                var cross = new GeometryGroup();
                cross.Children.Add(new LineGeometry(new Point(0, 10), new Point(20, 10)));
                cross.Children.Add(new LineGeometry(new Point(10, 0), new Point(10, 20)));
                CustomDotCursor.Fill = new DrawingBrush(new GeometryDrawing(null, new Pen(brush, 1.6), cross));
            }
            CustomDotCursor.Width = size; CustomDotCursor.Height = size;
        }
        private void UpdateCursorAtPoint(Point p) { if (SelectBtn.IsChecked == true || PointerBtn.IsChecked == true || _spaceDown || _settings.CursorStyle == "Arrow") { CustomDotCursor.Visibility = Visibility.Hidden; return; } CustomDotCursor.Visibility = Visibility.Visible; Canvas.SetLeft(CustomDotCursor, p.X - CustomDotCursor.Width / 2); Canvas.SetTop(CustomDotCursor, p.Y - CustomDotCursor.Height / 2); }
        private void MainInkCanvas_MouseMove(object sender, MouseEventArgs e) { _lastLaserActivityUtc = DateTime.UtcNow; UpdateCursorAtPoint(e.GetPosition(CursorCanvas)); }
        private void MainInkCanvas_MouseLeave(object sender, MouseEventArgs e) { CustomDotCursor.Visibility = Visibility.Hidden; }
        private void MainInkCanvas_MouseEnter(object sender, MouseEventArgs e) { if (SelectBtn.IsChecked != true && PointerBtn.IsChecked != true && !_spaceDown && _settings.CursorStyle != "Arrow") CustomDotCursor.Visibility = Visibility.Visible; }

        private double FitScale() { if (MainScroll == null || !(Workspace.Width > 0) || !(Workspace.Height > 0) || MainScroll.ViewportWidth <= 60 || MainScroll.ViewportHeight <= 60) return 1.0; return Math.Clamp(Math.Min((MainScroll.ViewportWidth - 41) / Workspace.Width, (MainScroll.ViewportHeight - 41) / Workspace.Height), 0.25, 8.0); }
        private void UpdateZoomUI() { if (ZoomPercentInput != null) ZoomPercentInput.Text = Math.Round(_zoom / FitScale() * 100) + "%"; if (_appLoaded) UpdateCursor(); }
        private void PerformZoom(double delta, Point? mp = null) { double oz = _zoom, nz = Math.Clamp(_zoom + delta, 0.25, 8.0); if (Math.Abs(nz - oz) < 0.001) return; Point tg = mp ?? new Point(MainScroll.ViewportWidth / 2.0, MainScroll.ViewportHeight / 2.0); double ux = (MainScroll.HorizontalOffset + tg.X) / oz, uy = (MainScroll.VerticalOffset + tg.Y) / oz; _zoom = nz; ZoomTransform.ScaleX = _zoom; ZoomTransform.ScaleY = _zoom; UpdateZoomUI(); Workspace.UpdateLayout(); MainScroll.ScrollToHorizontalOffset(ux * nz - tg.X); MainScroll.ScrollToVerticalOffset(uy * nz - tg.Y); UpdateCanvasCentering(); if (_activePage != null && _activePage.Kind == "Pdf") { _pdfQualityTimer.Stop(); _pdfQualityTimer.Start(); } }
        private void FitZoom_Click(object sender, RoutedEventArgs e) { IslandExpandToggle.IsChecked = false; MainScroll.UpdateLayout(); PerformZoom(FitScale() - _zoom); UpdateZoomUI(); MainScroll.ScrollToHorizontalOffset(0); MainScroll.ScrollToVerticalOffset(0); }
        private void ResetZoom100_Click(object sender, RoutedEventArgs e) { FitZoom_Click(sender, e); }
        private void ZoomPercentInput_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Enter) { if (double.TryParse(ZoomPercentInput.Text.Replace("%", "").Trim(), out double pct)) PerformZoom(pct / 100.0 * FitScale() - _zoom); UpdateZoomUI(); e.Handled = true; Workspace.Focus(); } }
        private void ZoomPercentInput_LostFocus(object sender, RoutedEventArgs e) { UpdateZoomUI(); }
        private void MainScroll_SizeChanged(object sender, SizeChangedEventArgs e) { if (_activePage != null && _activePage.PageSizePreset == 10 && _activePage.Kind == "Blank" && _activePage.CustomPageWidth == 0) RefreshBounds(); else UpdateCanvasCentering(); UpdateZoomUI(); }
        private void UpdateCanvasCentering() { if (Workspace == null || MainScroll == null) return; double cw = Workspace.Width * _zoom, ch = Workspace.Height * _zoom; var t = new Thickness((!double.IsNaN(cw) && MainScroll.ViewportWidth > cw) ? (MainScroll.ViewportWidth - cw) / 2.0 : 20, (!double.IsNaN(ch) && MainScroll.ViewportHeight > ch) ? (MainScroll.ViewportHeight - ch) / 2.0 : 20, 20, 20); if (Workspace.Margin != t) Workspace.Margin = t; }
        private void ZoomOut_Click(object sender, RoutedEventArgs e) { PerformZoom(-0.20); }
        private void ZoomIn_Click(object sender, RoutedEventArgs e) { PerformZoom(0.20); }
        private void MainScroll_PreviewMouseWheel(object sender, MouseWheelEventArgs e) { e.Handled = true; if (Keyboard.Modifiers == ModifierKeys.Control) PerformZoom(e.Delta > 0 ? 0.15 : -0.15, e.GetPosition(MainScroll)); else if (Keyboard.Modifiers == ModifierKeys.Shift) MainScroll.ScrollToHorizontalOffset(MainScroll.HorizontalOffset - e.Delta * 0.5); else MainScroll.ScrollToVerticalOffset(MainScroll.VerticalOffset - e.Delta * 0.5); }
        private void MainScroll_PreviewMouseDown(object sender, MouseButtonEventArgs e) { if (e.MiddleButton == MouseButtonState.Pressed || (_spaceDown && e.LeftButton == MouseButtonState.Pressed)) { StartPanning(e); e.Handled = true; } }
        private void MainScroll_PreviewMouseMove(object sender, MouseEventArgs e) { if (_isPanning) { var cur = e.GetPosition(this); MainScroll.ScrollToHorizontalOffset(_panScrollX - (cur.X - _panStart.X)); MainScroll.ScrollToVerticalOffset(_panScrollY - (cur.Y - _panStart.Y)); e.Handled = true; } }
        private void MainScroll_PreviewMouseUp(object sender, MouseButtonEventArgs e) { if (_isPanning && (e.MiddleButton == MouseButtonState.Released || e.LeftButton == MouseButtonState.Released)) { StopPanning(); e.Handled = true; } }
        private void MainScroll_LostMouseCapture(object sender, MouseEventArgs e) { if (_isPanning) StopPanning(); }

        private async void ImportPdf_Click(object sender, RoutedEventArgs e) { FileMenuToggle.IsChecked = false; var dlg = new OpenFileDialog { Filter = "PDF Files (*.pdf)|*.pdf" }; if (dlg.ShowDialog() != true) return; try { string dn = "pdf_" + Guid.NewGuid().ToString("N") + ".pdf", dest = System.IO.Path.Combine(_root, dn); File.Copy(dlg.FileName, dest, true); var doc = await Windows.Data.Pdf.PdfDocument.LoadFromFileAsync(await StorageFile.GetFileFromPathAsync(dest)); _pdfCache[dest] = doc; int ia = _activeSection.Pages.IndexOf(_activePage) + 1; NotePage fa = null; for (uint i = 0; i < doc.PageCount; i++) { using var pg = doc.GetPage(i); var np = new NotePage { Kind = "Pdf", PdfFileName = dn, PdfPageIndex = (int)i, PdfWidth = pg.Size.Width, PdfHeight = pg.Size.Height }; _activeSection.Pages.Insert(ia++, np); fa ??= np; } TouchModified(); RenderThumbs(); if (fa != null) SwitchPage(fa); ShowIslandPulse($"Imported {doc.PageCount} PDF pages", SafeColor("#60827D", Colors.Teal)); } catch (Exception ex) { MessageBox.Show("PDF Import failed: " + ex.Message); } }
        private void ImportImage_Click(object sender, RoutedEventArgs e) { FileMenuToggle.IsChecked = false; var dlg = new OpenFileDialog { Filter = "Images (*.png;*.jpg;*.jpeg;*.webp;*.bmp)|*.png;*.jpg;*.jpeg;*.webp;*.bmp" }; if (dlg.ShowDialog() != true) return; try { string dn = "img_" + Guid.NewGuid().ToString("N") + System.IO.Path.GetExtension(dlg.FileName), dest = System.IO.Path.Combine(_root, dn); File.Copy(dlg.FileName, dest, true); double w = 1123, h = 794; using (var fs = new FileStream(dest, FileMode.Open, FileAccess.Read, FileShare.Read)) { var dec = BitmapDecoder.Create(fs, BitmapCreateOptions.None, BitmapCacheOption.None); if (dec.Frames.Count > 0) { w = dec.Frames[0].PixelWidth; h = dec.Frames[0].PixelHeight; } } var np = new NotePage { Kind = "Image", ImageFileName = dn, ImageWidth = w, ImageHeight = h }; _activeSection.Pages.Insert(_activeSection.Pages.IndexOf(_activePage) + 1, np); TouchModified(); RenderThumbs(); SwitchPage(np); } catch (Exception ex) { MessageBox.Show("Image import failed: " + ex.Message); } }
        private void RemoveBackground_Click(object sender, RoutedEventArgs e) { FileMenuToggle.IsChecked = false; if (_activePage == null) return; string op = _activePage.PdfFileName, oi = _activePage.ImageFileName; _activePage.Kind = "Blank"; _activePage.PdfFileName = null; _activePage.ImageFileName = null; CleanupOrphanedAsset(op); CleanupOrphanedAsset(oi); _thumbCache.Remove(_activePage.Id); SwitchPage(_activePage); TouchModified(); }
        private void Export_Click(object sender, RoutedEventArgs e) { FileMenuToggle.IsChecked = false; IslandExpandToggle.IsChecked = false; ExportOverlay.Visibility = Visibility.Visible; ExportOverlay.Opacity = 0; ExportOverlay.BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(150))); }
        private void ExportCancel_Click(object sender, RoutedEventArgs e) { ExportOverlay.Visibility = Visibility.Collapsed; }

        private void ExportConfirm_Click(object sender, RoutedEventArgs e)
        {
            ExportOverlay.Visibility = Visibility.Collapsed; int mode = ExportBothRadio.IsChecked == true ? 0 : (ExportBgRadio.IsChecked == true ? 1 : 2); SaveActivePageStrokes();
            var dlg = new SaveFileDialog { Filter = "PDF (*.pdf)|*.pdf", FileName = $"{string.Join("_", _activeNotebook.Title.Split(System.IO.Path.GetInvalidFileNameChars()))} - {string.Join("_", _activeSection.Title.Split(System.IO.Path.GetInvalidFileNameChars()))}.pdf" };
            if (dlg.ShowDialog() != true) return;
            var sc = new Dictionary<string, PdfSharp.Pdf.PdfDocument>();
            try
            {
                using var output = new PdfSharp.Pdf.PdfDocument(); bool opt = OptimizeExportToggle.IsChecked == true;
                foreach (var pg in _activeSection.Pages)
                {
                    var st = (pg == _activePage) ? MainInkCanvas.Strokes.Clone() : LoadStrokes(_activeNotebook, pg);
                    if (pg.Kind == "Pdf" && !string.IsNullOrEmpty(pg.PdfFileName)) { string abs = System.IO.Path.Combine(_root, pg.PdfFileName); if (!sc.TryGetValue(abs, out var src)) { src = PdfReader.Open(abs, PdfDocumentOpenMode.Import); sc[abs] = src; } var sp = src.Pages[pg.PdfPageIndex]; if (mode == 2) { var op = output.AddPage(); op.Width = sp.Width; op.Height = sp.Height; if (st.Count > 0) { using var g = XGraphics.FromPdfPage(op); DrawStrokes(g, st, op.Width.Point / (pg.PdfWidth > 0 ? pg.PdfWidth : op.Width.Point), op.Height.Point / (pg.PdfHeight > 0 ? pg.PdfHeight : op.Height.Point), opt); } } else { var op = output.AddPage(sp); if (mode != 1 && st.Count > 0) { using var g = XGraphics.FromPdfPage(op, XGraphicsPdfPageOptions.Append); DrawStrokes(g, st, op.Width.Point / (pg.PdfWidth > 0 ? pg.PdfWidth : op.Width.Point), op.Height.Point / (pg.PdfHeight > 0 ? pg.PdfHeight : op.Height.Point), opt); } } }
                    else if (pg.Kind == "Image" && !string.IsNullOrEmpty(pg.ImageFileName)) { double w = pg.ImageWidth > 0 ? pg.ImageWidth : 1123, h = pg.ImageHeight > 0 ? pg.ImageHeight : 794; var op = output.AddPage(); op.Width = XUnit.FromPresentation(w); op.Height = XUnit.FromPresentation(h); using var g = XGraphics.FromPdfPage(op); g.ScaleTransform(72.0 / 96.0, 72.0 / 96.0); if (mode != 2) { try { using var xi = XImage.FromFile(System.IO.Path.Combine(_root, pg.ImageFileName)); g.DrawImage(xi, 0, 0, w, h); } catch { } } if (mode != 1 && st.Count > 0) DrawStrokes(g, st, 1, 1, opt); }
                    else { GetPageDimensions(pg.PageSizePreset, out double w, out double h); if (pg.CustomPageWidth > 0) w = pg.CustomPageWidth; if (pg.CustomPageHeight > 0) h = pg.CustomPageHeight; var op = output.AddPage(); op.Width = XUnit.FromPresentation(w); op.Height = XUnit.FromPresentation(h); using var g = XGraphics.FromPdfPage(op); g.ScaleTransform(72.0 / 96.0, 72.0 / 96.0); if (mode != 2) { Color bc = SafeColor(pg.BgColor, SafeColor("#EDE5DC", Colors.White)); g.DrawRectangle(new XSolidBrush(XColor.FromArgb(255, bc.R, bc.G, bc.B)), 0, 0, w, h); bool il = IsColorLight(bc); double gap = pg.GridGap >= 8 ? pg.GridGap : 40; var mp = new XPen(il ? XColor.FromArgb(14, 20, 18, 16) : XColor.FromArgb(10, 255, 255, 255), 0.5); var Mp = new XPen(il ? XColor.FromArgb(28, 20, 18, 16) : XColor.FromArgb(20, 255, 255, 255), 0.85); if (pg.GridPattern == 1) for (double y = gap * 0.5; y < h; y += gap) g.DrawLine(Mp, 0, y, w, y); else if (pg.GridPattern == 2) { double ng = Math.Max(6, gap * 0.6); for (double y = ng * 0.5; y < h; y += ng) g.DrawLine(Mp, 0, y, w, y); } else if (pg.GridPattern == 3) { for (double x = gap; x < w; x += gap) g.DrawLine(Mp, x, 0, x, h); for (double y = gap; y < h; y += gap) g.DrawLine(Mp, 0, y, w, y); } else if (pg.GridPattern == 4) { int c = 1; for (double x = gap / 2; x < w; x += gap / 2, c++) g.DrawLine(c % 2 == 0 ? Mp : mp, x, 0, x, h); c = 1; for (double y = gap / 2; y < h; y += gap / 2, c++) g.DrawLine(c % 2 == 0 ? Mp : mp, 0, y, w, y); } else if (pg.GridPattern == 5) { var db = new XSolidBrush(Mp.Color); for (double x = gap * 0.5; x < w; x += gap) for (double y = gap * 0.5; y < h; y += gap) g.DrawEllipse(db, x - 1.3, y - 1.3, 2.6, 2.6); } else if (pg.GridPattern == 6) { for (double x = gap * 0.5; x < w; x += gap) for (double y = gap * 0.5; y < h; y += gap) { g.DrawLine(Mp, x - 3, y, x + 3, y); g.DrawLine(Mp, x, y - 3, x, y + 3); } } else if (pg.GridPattern == 7) { double ih = gap * 1.7320508; for (double tx = 0; tx < w; tx += gap * 2) for (double ty = 0; ty < h; ty += ih) { g.DrawLine(Mp, tx + gap, ty, tx + gap, ty + ih); g.DrawLine(Mp, tx, ty + ih / 4, tx + gap * 2, ty + ih * 0.75); g.DrawLine(Mp, tx, ty + ih * 0.75, tx + gap * 2, ty + ih / 4); } } else if (pg.GridPattern == 8) { double hx = gap * 0.8660254; for (double tx = 0; tx < w; tx += gap * 2) for (double ty = 0; ty < h; ty += hx * 2) { g.DrawLine(Mp, tx + gap / 2, ty, tx + gap * 1.5, ty); g.DrawLine(Mp, tx + gap * 1.5, ty, tx + gap * 2, ty + hx); g.DrawLine(Mp, tx + gap * 2, ty + hx, tx + gap * 1.5, ty + hx * 2); g.DrawLine(Mp, tx + gap * 1.5, ty + hx * 2, tx + gap / 2, ty + hx * 2); g.DrawLine(Mp, tx + gap / 2, ty + hx * 2, tx, ty + hx); g.DrawLine(Mp, tx, ty + hx, tx + gap / 2, ty); } } else if (pg.GridPattern == 9) { int c = 1; for (double x = gap / 4; x < w; x += gap / 4, c++) g.DrawLine(c % 4 == 0 ? Mp : mp, x, 0, x, h); c = 1; for (double y = gap / 4; y < h; y += gap / 4, c++) g.DrawLine(c % 4 == 0 ? Mp : mp, 0, y, w, y); } } if (mode != 1 && st.Count > 0) DrawStrokes(g, st, 1, 1, opt); }
                }
                if (opt) { output.Options.FlateEncodeMode = PdfFlateEncodeMode.BestCompression; output.Options.NoCompression = false; }
                output.Save(dlg.FileName); ShowIslandPulse("Exported PDF", SafeColor("#8AB17D", Colors.LightGreen)); MessageBox.Show("Exported successfully!", "Success", MessageBoxButton.OK, MessageBoxImage.Information);
            }
            catch (Exception ex) { MessageBox.Show("Export failed: " + ex.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error); }
            finally { foreach (var d in sc.Values) d.Dispose(); }
        }

        private void DrawStrokes(XGraphics g, StrokeCollection strokes, double sx, double sy, bool opt)
        {
            foreach (Stroke st in strokes)
            {
                if (st.StylusPoints.Count == 0) continue;
                var outline = st.GetGeometry().GetFlattenedPathGeometry(opt ? 0.03 : 0.01, ToleranceType.Absolute);
                var path = new XGraphicsPath { FillMode = XFillMode.Winding };
                foreach (PathFigure figure in outline.Figures)
                {
                    path.StartFigure();
                    Point last = figure.StartPoint;
                    foreach (PathSegment segment in figure.Segments)
                    {
                        IEnumerable<Point> points = segment is PolyLineSegment poly ? poly.Points : new[] { ((LineSegment)segment).Point };
                        foreach (Point next in points) { path.AddLine(last.X * sx, last.Y * sy, next.X * sx, next.Y * sy); last = next; }
                    }
                    path.CloseFigure();
                }
                var c = st.DrawingAttributes.Color;
                int alpha = st.DrawingAttributes.IsHighlighter ? 128 : c.A;
                g.DrawPath(new XSolidBrush(XColor.FromArgb(alpha, c.R, c.G, c.B)), path);
            }
        }

        private void ShowRename(string t, string cur, Action<string> cb) { _renameCallback = cb; RenameTitle.Text = t; RenameInput.Text = cur; RenameOverlay.Visibility = Visibility.Visible; RenameOverlay.Opacity = 0; RenameOverlay.BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(150))); RenameInput.Focus(); RenameInput.SelectAll(); }
        private void RenameOk_Click(object sender, RoutedEventArgs e) { RenameOverlay.Visibility = Visibility.Collapsed; _renameCallback?.Invoke(RenameInput.Text); }
        private void RenameCancel_Click(object sender, RoutedEventArgs e) { RenameOverlay.Visibility = Visibility.Collapsed; }
        private void Window_Closing(object sender, System.ComponentModel.CancelEventArgs e) { PersistAll(); }
        private void Window_KeyUp(object sender, KeyEventArgs e) { if (e.Key == Key.Space && _spaceDown) { _spaceDown = false; if (_isPanning) StopPanning(); else ApplyPenAttributes(); } }

        private void Window_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (NotebookView.Visibility != Visibility.Visible) return;
            if (RenameOverlay.Visibility == Visibility.Visible) { if (e.Key == Key.Enter) { RenameOk_Click(null, null); e.Handled = true; } else if (e.Key == Key.Escape) { RenameCancel_Click(null, null); e.Handled = true; } return; }
            if (Keyboard.FocusedElement is System.Windows.Controls.Primitives.TextBoxBase) return;
            if (e.Key == Key.Escape && (ColorPopup.IsOpen || FileMenuPopup.IsOpen || CanvasMenuPopup.IsOpen || SettingsMenuPopup.IsOpen || DynamicIslandPopup.IsOpen)) { ColorPopup.IsOpen = false; FileMenuToggle.IsChecked = false; CanvasMenuToggle.IsChecked = false; SettingsMenuToggle.IsChecked = false; IslandExpandToggle.IsChecked = false; e.Handled = true; return; }
            if (e.Key == Key.Space && !_spaceDown) { _spaceDown = true; MainInkCanvas.EditingMode = InkCanvasEditingMode.None; MainInkCanvas.Cursor = Cursors.ScrollAll; UpdateCursor(); e.Handled = true; return; }
            if (Keyboard.Modifiers == (ModifierKeys.Control | ModifierKeys.Shift)) { if (e.Key == Key.C) { ClearInk_Click(null, null); e.Handled = true; return; } if (e.Key == Key.I) { MainInkCanvas.Visibility = MainInkCanvas.Visibility == Visibility.Visible ? Visibility.Hidden : Visibility.Visible; e.Handled = true; return; } if (e.Key == Key.Back || e.Key == Key.Delete) { DeletePageSafe(_activePage); e.Handled = true; return; } }
            if (Keyboard.Modifiers == ModifierKeys.Control)
            {
                if (e.Key >= Key.D1 && e.Key <= Key.D9) { int i = e.Key - Key.D1; if (i < _proInks.Length) SetInkColor(_proInks[i].Hex); e.Handled = true; return; }
                if (e.Key == Key.D0) { SetInkColor(_proInks[9].Hex); e.Handled = true; return; }
                if (e.Key == Key.A) { e.Handled = true; SelectBtn.IsChecked = true; MainInkCanvas.IsHitTestVisible = true; LaserInkCanvas.IsHitTestVisible = false; MainInkCanvas.EditingMode = InkCanvasEditingMode.Select; MainInkCanvas.UpdateLayout(); if (MainInkCanvas.Strokes.Count > 0) MainInkCanvas.Select(MainInkCanvas.Strokes); MainInkCanvas.Focus(); ShowIslandPulse($"Selected {MainInkCanvas.Strokes.Count} strokes", ((SolidColorBrush)Resources["ThemeAccentBrush"]).Color); return; }
                if (e.Key == Key.I) { ImportPdf_Click(null, null); e.Handled = true; return; } if (e.Key == Key.E) { Export_Click(null, null); e.Handled = true; return; }
                if (e.Key == Key.Z) { PerformUndo(); e.Handled = true; return; } if (e.Key == Key.Y) { PerformRedo(); e.Handled = true; return; } if (e.Key == Key.B) { ToggleSidebar_Click(null, null); e.Handled = true; return; }
                if (e.Key == Key.X) { var s = MainInkCanvas.GetSelectedStrokes(); if (s.Count > 0) { _copied = s.Clone(); MainInkCanvas.Strokes.Remove(s); } e.Handled = true; return; }
                if (e.Key == Key.C) { var s = MainInkCanvas.GetSelectedStrokes(); if (s.Count > 0) _copied = s.Clone(); e.Handled = true; return; }
                if (e.Key == Key.V) { PasteStrokes(); e.Handled = true; return; }
                if (e.Key == Key.D) { var s = MainInkCanvas.GetSelectedStrokes(); if (s.Count > 0) { var d = s.Clone(); var m = new Matrix(); m.Translate(24, 24); d.Transform(m, false); MainInkCanvas.Strokes.Add(d); SelectBtn.IsChecked = true; MainInkCanvas.EditingMode = InkCanvasEditingMode.Select; MainInkCanvas.UpdateLayout(); MainInkCanvas.Select(d); } e.Handled = true; return; }
                if (e.Key == Key.Right) { NextPage_Click(null, null); e.Handled = true; return; } if (e.Key == Key.Left) { PrevPage_Click(null, null); e.Handled = true; return; }
            }
            if (e.Key == Key.Delete) { var s = MainInkCanvas.GetSelectedStrokes(); if (s.Count > 0) { MainInkCanvas.Strokes.Remove(s); e.Handled = true; } return; }
            if (e.Key == Key.H) { ToggleZen_Click(null, null); e.Handled = true; return; } if (e.Key == Key.F) { FitZoom_Click(null, null); e.Handled = true; return; } if (e.Key == Key.R) { ResetZoom100_Click(null, null); e.Handled = true; return; }
            if (e.Key == Key.PageUp) { ShiftActivePageSelection(-1); e.Handled = true; return; } if (e.Key == Key.PageDown) { ShiftActivePageSelection(1); e.Handled = true; return; }
            if (e.Key == Key.Left) { MainScroll.ScrollToHorizontalOffset(MainScroll.HorizontalOffset - 60); e.Handled = true; return; } if (e.Key == Key.Right) { MainScroll.ScrollToHorizontalOffset(MainScroll.HorizontalOffset + 60); e.Handled = true; return; }
            if (e.Key == Key.Up) { MainScroll.ScrollToVerticalOffset(MainScroll.VerticalOffset - 60); e.Handled = true; return; } if (e.Key == Key.Down) { MainScroll.ScrollToVerticalOffset(MainScroll.VerticalOffset + 60); e.Handled = true; return; }
            if (e.Key == Key.P) { PenBtn.IsChecked = true; e.Handled = true; } else if (e.Key == Key.M) { HighlightBtn.IsChecked = true; e.Handled = true; } else if (e.Key == Key.E) { EraserBtn.IsChecked = true; e.Handled = true; } else if (e.Key == Key.S) { SelectBtn.IsChecked = true; e.Handled = true; } else if (e.Key == Key.L) { LaserBtn.IsChecked = true; e.Handled = true; } else if (e.Key == Key.Escape) { PointerBtn.IsChecked = true; e.Handled = true; }
        }

        private void PasteStrokes() { if (_copied == null || _copied.Count == 0) return; var ns = _copied.Clone(); var b = ns.GetBounds(); if (b.IsEmpty) return; Point m = Mouse.GetPosition(MainInkCanvas); if (m.X < 0 || m.Y < 0 || m.X > MainInkCanvas.Width || m.Y > MainInkCanvas.Height) m = new Point((MainScroll.HorizontalOffset + MainScroll.ViewportWidth / 2.0) / _zoom, (MainScroll.VerticalOffset + MainScroll.ViewportHeight / 2.0) / _zoom); var mat = new Matrix(); mat.Translate(m.X - (b.Left + b.Width / 2), m.Y - (b.Top + b.Height / 2)); ns.Transform(mat, false); SelectBtn.IsChecked = true; MainInkCanvas.IsHitTestVisible = true; LaserInkCanvas.IsHitTestVisible = false; MainInkCanvas.EditingMode = InkCanvasEditingMode.Select; MainInkCanvas.Strokes.Add(ns); MainInkCanvas.UpdateLayout(); MainInkCanvas.Select(ns); MainInkCanvas.Focus(); }
    }
}
ANYDRAW_EOF

if [ "$NO_BUILD" = false ]; then
  echo "==> Building Release..."
  dotnet build -c Release
  echo "==> BUILD COMPLETE: Anydraw Ultimate Apex Omni v210."
else
  echo "==> Source written (--no-build mode)."
fi
