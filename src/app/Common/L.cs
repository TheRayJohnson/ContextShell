using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Markup;

namespace ContextShell.UI
{
	/// <summary>
	/// UI localization. The English text is the key: a string with no translation shows in English.
	/// The language follows the Windows display language, like the right-click menu does. Each language
	/// is one file in Common/Lang (English, a tab, the translation), built into both apps.
	/// Set CONTEXTSHELL_LANG (for example zh-CN or en) to try another language.
	/// </summary>
	public static class L
	{
		private static readonly string Code = Pick();
		private static readonly Dictionary<string, string> Strings = Load(Code);

		private static string Pick()
		{
			var name = Environment.GetEnvironmentVariable("CONTEXTSHELL_LANG");
			if(string.IsNullOrEmpty(name))
				name = CultureInfo.CurrentUICulture.Name;
			switch(name.ToLowerInvariant())
			{
				// Simplified Chinese only. Traditional Chinese (zh-TW, zh-HK) has no translation yet.
				case "zh-cn": case "zh-sg": case "zh-hans": case "zh-hans-cn": case "zh-hans-sg":
					return "zh-CN";
				default:
					return null;
			}
		}

		private static Dictionary<string, string> Load(string code)
		{
			var strings = new Dictionary<string, string>(StringComparer.Ordinal);
			var stream = code == null ? null : typeof(L).Assembly.GetManifestResourceStream($"ContextShell.Lang.{code}.txt");
			if(stream == null)
				return strings;
			using(var reader = new StreamReader(stream, Encoding.UTF8))
			{
				string line;
				while((line = reader.ReadLine()) != null)
				{
					int tab = line.IndexOf('\t');
					if(tab > 0 && line[0] != '#')
						strings[line.Substring(0, tab)] = line.Substring(tab + 1);
				}
			}
			return strings;
		}

		/// <summary>Toggle switch labels, for control templates, which Apply doesn't reach.</summary>
		public static string On => T("On");
		public static string Off => T("Off");

		/// <summary>What goes between two sentences. Chinese full stops need no space after them.</summary>
		public static string Gap => Code == null ? " " : "";

		/// <summary>The translation of an English string, or the string itself.</summary>
		public static string T(string english) =>
			english != null && Strings.TryGetValue(english, out var t) ? t : english;

		/// <summary>Translate a format string, then fill in its {0}, {1} placeholders.</summary>
		public static string F(string english, params object[] args) => string.Format(T(english), args);

		/// <summary>
		/// Translate the text written in a window's or page's XAML. Call right after InitializeComponent,
		/// before code fills in anything that must stay as it is (theme names, paths).
		/// </summary>
		public static void Apply(FrameworkElement root)
		{
			if(Strings.Count == 0)
				return;
			// Tells WPF which glyph shapes to use: Chinese and Japanese share characters but draw them differently.
			root.Language = XmlLanguage.GetLanguage(Code);
			Translate(root);
		}

		private static void Translate(DependencyObject node)
		{
			if(node is Window window)
				window.Title = T(window.Title);
			if(node is TextBlock block && Strings.TryGetValue(block.Text, out var text))
				block.Text = text;
			if(node is ContentControl control && control.Content is string content)
				control.Content = T(content);
			if(node is FrameworkElement element && element.ToolTip is string tip)
				element.ToolTip = T(tip);
			var name = AutomationProperties.GetName(node);
			if(!string.IsNullOrEmpty(name))
				AutomationProperties.SetName(node, T(name));

			foreach(var child in LogicalTreeHelper.GetChildren(node))
			{
				if(child is DependencyObject d)
					Translate(d);
			}
		}
	}
}
